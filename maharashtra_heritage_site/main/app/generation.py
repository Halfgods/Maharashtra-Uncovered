"""On-demand 3D generation via a local OpenCode agent (MVP/showcase mode).

Flow: /view-3d finds no model -> creates a generation_jobs doc -> spawns a
background thread that calls our Node sidecar (sidecar/opencode-sidecar.mjs,
official @opencode/client SDK: Service.ensure() + auth headers, session
create/prompt/wait). The agent collects reference photos itself, builds the
model with Sculta, exports GLB, then runs scripts/finish_generation.py
(Cloudinary upload + Mongo update). The finish script is the completion
signal: if the session ends without it, the job is marked failed.

The sidecar must be running separately (`node sidecar/opencode-sidecar.mjs`).
Hosted deployments have no OpenCode/Sculta sidecar, so generation is
unavailable there (previously generated models in Mongo/Cloudinary serve fine).
"""
import threading
from datetime import datetime, timezone

import httpx
from bson import ObjectId

from . import database
from .config import PROJECT_ROOT, settings


def opencode_available() -> bool:
    """True when the OpenCode SDK sidecar is running and healthy."""
    try:
        r = httpx.get(f"{settings.opencode_sidecar_url}/health", timeout=3)
        return r.status_code == 200
    except httpx.HTTPError:
        return False


def build_prompt(site: dict, job_id: str, glb_path: str) -> str:
    sid = site["id"]
    name = site["name_of_heritage_site"]
    image_url = site.get("image_url") or "(none stored - find references on the web)"
    return f"""Generate a stylized low-poly 3D model (GLB) of the heritage site "{name}" (category: {site.get('category')}, Maharashtra, India).

Reference images are for YOU (the agent) only - collect them yourself from the internet before modelling:
- Starting photo: {image_url}
- Using your web search / browser / shell tools, find at least 3-4 MORE reference photos of this exact place from MULTIPLE sources (for example Wikimedia Commons / the Wikipedia article's images, and travel or photography web pages) and from different angles (front, side, aerial/top if available).
- Download those images and actually look at them to understand the real shape, proportions and key features. Do not model from the starting photo alone, and do not invent features you did not see in any reference.

Steps you MUST follow:
1. Use the Sculta MCP tools available in this session (sculta eval/export) to write Sculta-Pipe code (Z-up, meters) for a recognizable simplified model of this place: correct overall silhouette and key features only, ground at z=0, centered at origin, roughly 10-30 metres across, low poly. Iterate: eval with strict=true, render a PNG preview, inspect it, and fix the shape until it looks like the place.
2. Export the final model as GLB to this exact absolute path: {glb_path}
3. Then run exactly this command from the project root to upload the GLB and save its URL:
   ./bin/python scripts/finish_generation.py --site-id {sid} --job-id {job_id} --glb {glb_path}
4. Reply with exactly one line: DONE <cloudinary_url>  (the URL printed by the script), or FAILED <reason>.

Do not edit any other files. Do not update the database yourself; only via the finish script in step 3."""


def _set_job(job_id: str, **fields):
    fields["updated_at"] = datetime.now(timezone.utc)
    database.generation_jobs_collection().update_one({"_id": ObjectId(job_id)}, {"$set": fields})


def _run(job_id: str, site: dict) -> None:
    from .media import slugify
    glb_path = str(PROJECT_ROOT / "main" / "generated" / "models" / f"{slugify(site['name_of_heritage_site'])}.glb")
    session_id = None
    try:
        _set_job(job_id, status="generating", error=None)
        r = httpx.post(f"{settings.opencode_sidecar_url}/generate", json={
            "title": f"heritage-3d:{site['name_of_heritage_site']}",
            "directory": str(PROJECT_ROOT),
            "prompt": build_prompt(site, job_id, glb_path),
        }, timeout=1800)
        if r.status_code != 200:
            raise RuntimeError(f"sidecar HTTP {r.status_code}: {r.text[:300]}")
        session_id = (r.json() or {}).get("session_id")
        _set_job(job_id, session_id=session_id)
        job = database.generation_jobs_collection().find_one({"_id": ObjectId(job_id)})
        if not job or job.get("status") != "done":
            _set_job(job_id, status="failed",
                     error=f"agent session {session_id} ended without finishing generation")
    except Exception as e:
        try:
            _set_job(job_id, status="failed", error=str(e)[:500])
        except Exception:
            pass


def latest_job(site_id: str) -> dict | None:
    doc = database.generation_jobs_collection().find_one(
        {"site_id": site_id}, sort=[("created_at", -1)])
    return database.serialize(doc) if doc else None


def trigger_generation(site: dict) -> str:
    """Create a job doc and spawn the background agent run. Returns job id."""
    doc = database.generation_jobs_collection().insert_one({
        "site_id": site["id"],
        "site_name": site["name_of_heritage_site"],
        "status": "queued",
        "image_url": site.get("image_url"),
        "result_url": None,
        "error": None,
        "session_id": None,
        "created_at": datetime.now(timezone.utc),
        "updated_at": datetime.now(timezone.utc),
    })
    job_id = str(doc.inserted_id)
    threading.Thread(target=_run, args=(job_id, site), daemon=True).start()
    return job_id

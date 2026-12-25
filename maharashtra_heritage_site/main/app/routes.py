import asyncio
import re
import time
from datetime import datetime, timezone
from pathlib import Path
from threading import Lock

from bson import ObjectId
from fastapi import APIRouter, File, Form, HTTPException, Query, UploadFile, WebSocket, WebSocketDisconnect
from fastapi.responses import FileResponse, HTMLResponse, JSONResponse
from pymongo.errors import PyMongoError

from . import database
from .gnani import GnaniError, fact_for_site
from .media import cloudinary_configured, delete_media, extract_video_frame, story_audio_path, store_media, synthesize_story_audio, slugify
from .email import send_rejection_email
from .generation import latest_job, opencode_available, trigger_generation
from .verify import verify_contribution
from .config import settings

router = APIRouter()


def _coll():
    return database.sites_collection()


def resolve_site(site_id: str | None = None, name: str | None = None) -> dict:
    site_id = site_id.strip() if site_id else None
    name = name.strip() if name else None
    coll = _coll()
    doc = None
    try:
        if site_id:
            if ObjectId.is_valid(site_id):
                doc = coll.find_one({"_id": ObjectId(site_id)})
            if not doc:
                raise HTTPException(status_code=404, detail=f"site id not found: {site_id}")
        elif name:
            doc = coll.find_one({"name_of_heritage_site": {"$regex": f"^{re.escape(name)}$", "$options": "i"}})
            if not doc:
                doc = coll.find_one({"name_of_heritage_site": {"$regex": re.escape(name), "$options": "i"}})
            if not doc:
                raise HTTPException(status_code=404, detail=f"site not found: {name}")
        else:
            doc = next(coll.aggregate([{"$sample": {"size": 1}}]), None)
            if not doc:
                raise HTTPException(status_code=503, detail="no heritage sites in database")
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=503, detail=f"database unavailable: {type(e).__name__}")
    return database.serialize(doc)


@router.get("/health")
def health():
    return {"status": "ok", "mongo": database.ping()}


@router.get("/")
def list_sites():
    """Full heritage-site list from MongoDB."""
    try:
        docs = list(_coll().find())
    except Exception as e:
        raise HTTPException(status_code=503, detail=f"database unavailable: {e}")
    return [database.serialize(d) for d in docs]


_STOP_TOKENS = {"fort", "temple", "caves", "cave", "maharashtra", "india", "the", "of", "and"}


def detect_site_from_query(query: str) -> dict | None:
    """Find the DB site whose distinctive name tokens all appear in the query."""
    qtokens = set(re.findall(r"[a-z0-9]+", query.lower()))
    best, best_score = None, (0, 0)
    try:
        docs = list(_coll().find({}, {"name_of_heritage_site": 1}))
    except Exception as e:
        raise HTTPException(status_code=503, detail=f"database unavailable: {type(e).__name__}")
    for d in docs:
        core = [t for t in re.findall(r"[a-z0-9]+", d["name_of_heritage_site"].lower())
                if len(t) >= 3 and t not in _STOP_TOKENS]
        if core and all(t in qtokens for t in core):
            score = (len(core), len(d["name_of_heritage_site"]))
            if score > best_score:
                best, best_score = d, score
    return database.serialize(best) if best else None


@router.get("/fact")
def fact(query: str | None = Query(default=None, description="user question, e.g. tell me about Ajanta cave, kisne aur kab banaya"),
         lang: str = Query(default="en", description="en | hi | mr")):
    """LLM detail/facts (answering `query` if given) with a web-verified source link."""
    effective_query = (query or "").strip() or None
    if effective_query:
        site = detect_site_from_query(effective_query)
    else:
        site = resolve_site()
    try:
        result = fact_for_site(site, lang=lang, question=effective_query)
    except GnaniError as e:
        raise HTTPException(status_code=502, detail=f"LLM error: {e}")
    except Exception as e:
        raise HTTPException(status_code=502, detail=f"fact generation failed: {e}")
    # Chatbot-style contract: {response (markdown), source_link: [...], source: "ai model"}
    return result


@router.get("/stories")
def stories(name: str | None = Query(default=None),
            id: str | None = Query(default=None),
            lang: str = Query(default="en", description="en | hi | mr"),
            voice: str | None = Query(default=None, description="Gnani TTS voice name"),
            refresh: bool = Query(default=False)):
    """Emotional LLM story (Gnani emotion tags) -> TTS voice -> mp3 audio"""
    site = resolve_site(site_id=id, name=name)
    out_mp3 = story_audio_path(site, lang)
    if out_mp3.exists() and not refresh:
        return FileResponse(out_mp3, media_type="audio/mpeg",
                            filename=f"{slugify(site['name_of_heritage_site'])}-story.mp3")
    work = settings.generated_dir / ("work-" + slugify(site["name_of_heritage_site"]))
    work.mkdir(parents=True, exist_ok=True)
    try:
        audio_path, engine, _text = synthesize_story_audio(site, lang, voice, work)
        out_mp3.write_bytes(audio_path.read_bytes())
    except GnaniError as e:
        raise HTTPException(status_code=502, detail=f"story/tts error: {e}")
    except Exception as e:
        raise HTTPException(status_code=502, detail=f"story generation failed: {e}")
    return FileResponse(out_mp3, media_type="audio/mpeg",
                        filename=f"{slugify(site['name_of_heritage_site'])}-story.mp3",
                        headers={"X-TTS-Engine": engine, "X-Site": site["name_of_heritage_site"]})


# ------------------------------------------------------------- contributions
IMAGE_EXTS = {".jpg", ".jpeg", ".png", ".webp"}
VIDEO_EXTS = {".mp4", ".mov", ".webm", ".mkv"}
# Frontend compresses/resizes uploads before sending (user decision,
# 2026-12-22); backend keeps only a generous safety cap.
MAX_IMAGE_BYTES = 25 * 1024 * 1024
MAX_VIDEO_BYTES = 25 * 1024 * 1024


@router.post("/contributions", status_code=201)
async def create_contribution(
    contributor_name: str = Form(...),
    contributor_email: str = Form(...),
    text: str = Form(..., description="visitor experience (any length)"),
    site_id: str | None = Form(default=None),
    site_name: str | None = Form(default=None),
    file: UploadFile = File(...),
):
    """App-user contribution: name + email + experience text + image/video (frontend compresses; max 10MB for Cloudinary).

    Fully automatic AI verification (no human check): blur/resolution,
    place match (EXIF GPS / user GPS / Gemini vision), image vulgarity
    (Gemini), text relevance + abuse (Gnani LLM).
    All checks pass -> stored in MongoDB (media on Cloudinary if configured).
    Any failure -> nothing stored, rejection email sent, 422 with per-check results.
    """
    if not (site_id and site_id.strip()) and not (site_name and site_name.strip()):
        raise HTTPException(status_code=422, detail="site_id or site_name is required")

    site = resolve_site(site_id=site_id, name=site_name)
    data = await file.read()
    # Cloudinary free/demo environments cap uploads at 10MB — reject early
    # with a clear message instead of spending AI calls then failing upload.
    if cloudinary_configured() and len(data) > 10 * 1024 * 1024:
        raise HTTPException(status_code=413,
                            detail="file too large for Cloudinary (max 10MB) - compress karke bhejo")
    ext = Path(file.filename or "").suffix.lower()
    if ext in IMAGE_EXTS:
        kind, check_bytes = "image", data
        if len(data) > MAX_IMAGE_BYTES:
            raise HTTPException(status_code=413, detail="image too large (max 25MB)")
    elif ext in VIDEO_EXTS:
        kind = "video"
        if len(data) > MAX_VIDEO_BYTES:
            raise HTTPException(status_code=413, detail="video too large (max 25MB)")
        try:
            check_bytes = extract_video_frame(data, ext)
        except Exception as e:
            raise HTTPException(status_code=422, detail=f"could not read video frame: {e}")
    else:
        raise HTTPException(status_code=422, detail=f"unsupported file type: {ext or 'unknown'}")

    all_names = [d["name_of_heritage_site"] for d in _coll().find({}, {"name_of_heritage_site": 1})]
    try:
        checks = verify_contribution(site, check_bytes, text, all_names)
    except Exception as e:
        raise HTTPException(status_code=422, detail=f"verification failed to run: {e}")

    if not checks["passed"]:
        email_status = send_rejection_email(
            contributor_email, contributor_name, site["name_of_heritage_site"], checks["failed"])
        return JSONResponse(
            status_code=422,
            content={"detail": "contribution failed AI verification and was removed",
                     "failed_checks": checks["failed"], "checks": checks,
                     "rejection_email": email_status},
        )

    try:
        stored = store_media(data, file.filename or "upload", kind)
    except Exception as e:
        msg = str(e)
        if "too large" in msg.lower() or "maximum is" in msg.lower():
            raise HTTPException(status_code=413,
                                detail=f"file too large for Cloudinary (max 10MB) - compress karke bhejo")
        raise HTTPException(status_code=502, detail=f"media upload failed: {msg[:200]}")
    doc = {
        "site_id": site["id"],
        "site_name": site["name_of_heritage_site"],
        "type": kind,
        "media_url": stored["url"],
        "media_public_id": stored["public_id"],
        "storage": stored["storage"],
        "text": text,
        "contributor_name": contributor_name,
        "contributor_email": contributor_email,
        "status": "approved",  # auto-approved: all AI checks passed, no human review
        "checks": checks,
        "created_at": datetime.now(timezone.utc),
    }
    try:
        result = database.contributions_collection().insert_one(doc)
    except Exception:
        delete_media(stored)
        raise HTTPException(status_code=503, detail="database unavailable")
    return database.serialize(database.contributions_collection().find_one({"_id": result.inserted_id}))


@router.get("/contributions")
def list_contributions():
    try:
        return [database.serialize(d) for d in database.contributions_collection().find({})]
    except Exception as e:
        raise HTTPException(status_code=503, detail=f"database unavailable: {type(e).__name__}")


def _sketchfab_embed_url(url: str) -> str | None:
    m = re.search(r"([0-9a-f]{32})", url or "")
    return f"https://sketchfab.com/models/{m.group(1)}/embed" if m else None


def _saved_glb(site: dict) -> Path | None:
    """Only offer a completed site's own exported file as a CDN fallback."""
    if not site.get("generated_3d_model"):
        return None
    name = slugify(site["name_of_heritage_site"])
    path = settings.generated_dir.parent / "models" / f"{name}.glb"
    return path if name and not path.is_symlink() and path.is_file() else None


def _job_age(job: dict) -> float:
    updated = job.get("updated_at") or job.get("created_at")
    if not updated:
        return float("inf")
    # PyMongo's default naive datetimes are UTC, even on a laptop in IST.
    if updated.tzinfo is None:
        updated = updated.replace(tzinfo=timezone.utc)
    return (datetime.now(timezone.utc) - updated).total_seconds()


def _failed_model(base: dict, job_id: str) -> dict:
    # Raw worker errors can contain paths and private service details.
    return {**base, "model_type": "failed", "url": None, "job_id": job_id,
            "detail": "generation failed; retry in two minutes"}


# The laptop runs one Uvicorn process. Serialize just the job lookup and
# creation so a WebSocket and a simultaneous GET cannot start two agents.
_generation_lock = Lock()


def _model_payload(site: dict) -> dict:
    ready = _ready_model_payload(site)
    if ready:
        return ready
    base = {"site_id": site["id"], "site_name": site["name_of_heritage_site"]}
    if not opencode_available():
        return {**base, "model_type": "unavailable", "url": None,
                "detail": "No model is available and the 3D generator is offline."}
    with _generation_lock:
        job = latest_job(site["id"])
        if job and job["status"] == "failed" and _job_age(job) < 120:
            return _failed_model(base, job["id"])
        if job and job["status"] == "done":
            # The first lookup may have raced the finish script.
            ready = _ready_model_payload(resolve_site(site_id=site["id"]))
            if ready:
                return ready
        if job and job["status"] in ("queued", "generating"):
            job_id = job["id"]
        else:
            job_id = trigger_generation(site)
    return {**base, "model_type": "generating", "url": None,
            "job_id": job_id, "retry_after": 15}


@router.get("/view-3d")
def view_3d(id: str = Query(..., description="mongo site id"), cached: bool = False):
    """Resolve the best 3D model for a site, generating one if needed.

    model_type flag tells the frontend which renderer to use:
    "sketchfab" -> Sketchfab embed, "glb" -> model-viewer/three.js GLB,
    "generating" (202) -> poll again, "unavailable" -> no model/worker.
    Generation runs via a local OpenCode agent + Sculta (MVP/tunnel mode);
    on hosted servers without that worker it returns 503 instead.
    `cached=true` only reads the saved GLB, without starting generation.
    """
    if not id.strip():
        raise HTTPException(status_code=422, detail="id is required")
    site = resolve_site(site_id=id)
    if cached:
        path = _saved_glb(site)
        if path is None:
            raise HTTPException(status_code=404, detail="no saved 3D file for this site")
        return FileResponse(path, media_type="model/gltf-binary")
    try:
        result = _model_payload(site)
    except PyMongoError as exc:
        raise HTTPException(status_code=503, detail="database unavailable") from exc
    status = {"generating": 202, "failed": 503, "unavailable": 503}.get(result["model_type"], 200)
    return JSONResponse(status_code=status, content=result)


def _ready_model_payload(site: dict) -> dict | None:
    base = {"site_id": site["id"], "site_name": site["name_of_heritage_site"]}
    if site.get("3d_model"):
        return {**base, "model_type": "sketchfab", "url": site["3d_model"],
                "embed_url": _sketchfab_embed_url(site["3d_model"])}
    if site.get("generated_3d_model"):
        payload = {**base, "model_type": "glb", "url": site["generated_3d_model"], "format": "glb"}
        if _saved_glb(site) is not None:
            payload["fallback_url"] = f"view-3d?id={site['id']}&cached=true"
        return payload
    return None


@router.websocket("/view-3d/ws")
async def view_3d_ws(websocket: WebSocket, id: str = Query(...)):
    """Realtime twin of GET /view-3d: pushes the result when generation ends.

    Protocol (server -> client JSON messages):
      {model_type:"sketchfab"|"glb", url, ...}   ready (then close 1000)
      {model_type:"generating", job_id, ...}    generation running (initial)
      {event:"ping", model_type:"generating"}   heartbeat while waiting
      {model_type:"failed"|"unavailable"|"error", detail}  (then close)
    The client may disconnect anytime; generation continues in the
    background and the result is cached in Mongo/Cloudinary.
    """
    await websocket.accept()
    try:
        if not id.strip():
            await websocket.send_json({"model_type": "error", "url": None, "detail": "id is required"})
            await websocket.close(code=1008)
            return
        site = await asyncio.to_thread(resolve_site, site_id=id)
        result = await asyncio.to_thread(_model_payload, site)
    except HTTPException as e:
        await websocket.send_json({"model_type": "error", "url": None, "detail": e.detail})
        await websocket.close(code=1011 if e.status_code >= 500 else 1008)
        return
    except PyMongoError:
        await websocket.send_json({"model_type": "error", "url": None, "detail": "database unavailable"})
        await websocket.close(code=1011)
        return

    try:
        await websocket.send_json(result)
    except (WebSocketDisconnect, RuntimeError):
        return
    if result["model_type"] != "generating":
        await websocket.close(code=1000)
        return

    base = {"site_id": site["id"], "site_name": site["name_of_heritage_site"]}
    job_id = result["job_id"]
    deadline = time.monotonic() + 900
    polls = 0
    try:
        while time.monotonic() < deadline:
            await asyncio.sleep(3)
            polls += 1
            fresh = await asyncio.to_thread(resolve_site, site_id=site["id"])
            ready = _ready_model_payload(fresh)
            if ready:
                await websocket.send_json(ready)
                break
            job = await asyncio.to_thread(latest_job, site["id"])
            if job and job.get("status") == "failed":
                await websocket.send_json(_failed_model(base, job["id"]))
                break
            if polls % 7 == 0:  # ~21s heartbeat keeps proxies/browsers happy
                await websocket.send_json({"event": "ping", **base, "model_type": "generating",
                                           "url": None, "job_id": job_id})
        else:
            await websocket.send_json({**base, "model_type": "failed", "url": None, "job_id": job_id,
                                       "detail": "generation timed out waiting (still running in background; reconnect to check)"})
    except WebSocketDisconnect:
        return
    except (PyMongoError, HTTPException):
        await websocket.send_json({**base, "model_type": "error", "url": None,
                                   "detail": "could not check generation status"})
        await websocket.close(code=1011)
        return
    try:
        await websocket.close(code=1000)
    except Exception:
        pass


DEMO_HTML = """<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<title>Maharashtra Heritage — View in 3D (WebSocket demo)</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<script type="module" src="https://ajax.googleapis.com/ajax/libs/model-viewer/3.5.0/model-viewer.min.js"></script>
<style>
 body{font-family:system-ui,sans-serif;background:#111;color:#eee;margin:20px}
 select,button{font-size:16px;padding:8px 12px}
 #viewer{margin-top:16px;background:#222;min-height:340px;display:flex;align-items:center;justify-content:center}
 #viewer iframe{width:100%;height:480px;border:0}
 model-viewer{width:100%;height:480px}
 #log{background:#000;color:#8f8;padding:10px;height:180px;overflow:auto;white-space:pre-wrap;font-size:13px}
</style></head><body>
<h2>View in 3D — WebSocket demo</h2>
<p>Sketchfab/ready GLB turant khulega. Bina model wali site pe generation trigger hoga aur yahin live events aayenge.</p>
<select id="site"></select>
<button id="btn">View in 3D</button>
<span id="status"></span>
<div id="viewer">Model yahan dikhega</div>
<pre id="log"></pre>
<script>
const sel=document.getElementById('site'), log=document.getElementById('log'),
      viewer=document.getElementById('viewer'), status=document.getElementById('status');
let ws=null;
function say(m){log.textContent+=m+"\\n"; log.scrollTop=log.scrollHeight;}
fetch('/').then(r=>r.json()).then(sites=>{
  for(const s of sites){
    const o=document.createElement('option'); o.value=s.id;
    const badge = s['3d_model'] ? ' [sketchfab]' : (s.generated_3d_model ? ' [glb]' : '');
    o.textContent=s.name_of_heritage_site+badge; sel.appendChild(o);
  }
});
document.getElementById('btn').onclick=()=>{
  if(ws){try{ws.close()}catch(e){}}
  const id=sel.value, proto=location.protocol==='https:'?'wss':'ws';
  const url=`${proto}://${location.host}/view-3d/ws?id=${encodeURIComponent(id)}`;
  say('Connecting '+url); status.textContent='Connecting…';
  ws=new WebSocket(url);
  ws.onmessage=(ev)=>{
    const d=JSON.parse(ev.data); say(JSON.stringify(d,null,1));
    if(d.event==='ping'){status.textContent='Generating 3D model…'; return;}
    if(d.model_type==='sketchfab'){
      status.textContent='Sketchfab model';
      viewer.innerHTML=`<iframe title="Sketchfab" allowfullscreen src="${d.embed_url||d.url}"></iframe>`;
    } else if(d.model_type==='glb'){
      status.textContent='Generated GLB model';
      viewer.innerHTML=`<model-viewer src="${d.url}" camera-controls auto-rotate></model-viewer>`;
    } else if(d.model_type==='generating'){
      status.textContent='Generating 3D model… (agent Sculta se bana raha hai)';
    } else {
      status.textContent=(d.model_type||'error')+': '+(d.detail||'');
    }
  };
  ws.onclose=()=>say('[socket closed]');
  ws.onerror=()=>say('[socket error]');
};
</script></body></html>"""


@router.get("/view-3d-demo", response_class=HTMLResponse)
def view_3d_demo():
    """Small demo page proving the WebSocket flow (Swagger UI cannot test WS)."""
    return HTMLResponse(DEMO_HTML)


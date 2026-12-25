"""Finish step for agent-generated 3D models (run by the OpenCode agent).

Uploads the GLB to Cloudinary (via app.media.store_media), saves its URL on
the site doc as `generated_3d_model`, marks the generation job done, and
prints the cloudinary URL on stdout (last line) for the agent to echo.

Usage:
  ./bin/python scripts/finish_generation.py --site-id <id> --job-id <id> --glb <path.glb>
"""
import argparse
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from bson import ObjectId  # noqa: E402

from main.app import database  # noqa: E402
from main.app.media import store_media  # noqa: E402


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--site-id", required=True)
    ap.add_argument("--job-id", required=True)
    ap.add_argument("--glb", required=True)
    args = ap.parse_args()

    glb = Path(args.glb)
    if not glb.exists() or glb.stat().st_size == 0:
        raise SystemExit(f"GLB not found or empty: {glb}")
    data = glb.read_bytes()
    stored = store_media(data, glb.name, "video")  # kind only affects local fallback suffix
    url = stored["url"]
    sites = database.sites_collection()
    sites.update_one({"_id": ObjectId(args.site_id)},
                     {"$set": {"generated_3d_model": url}})
    database.generation_jobs_collection().update_one(
        {"_id": ObjectId(args.job_id)},
        {"$set": {"status": "done", "result_url": url, "storage": stored["storage"],
                  "error": None, "updated_at": datetime.now(timezone.utc)}})
    print(url)


if __name__ == "__main__":
    main()

import re
import subprocess
import uuid
from pathlib import Path

from .config import settings
from .gnani import story_for_site, tts_synthesize


def slugify(name: str) -> str:
    s = re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")
    return s[:60] or "site"


def synthesize_story_audio(site: dict, lang: str, voice: str | None, work: Path) -> tuple[Path, str, str]:
    """LLM story (with Gnani emotion tags) -> Gnani TTS MP3. Returns (path, engine, text)."""
    text = story_for_site(site, lang=lang)
    (work / "story.txt").write_text(text, encoding="utf-8")
    mp3 = tts_synthesize(text, voice=voice, lang=lang)
    audio_path = work / "voice.mp3"
    audio_path.write_bytes(mp3)
    return audio_path, "gnani-timbre", text


def story_audio_path(site: dict, lang: str = "en") -> Path:
    return settings.generated_dir / f"{slugify(site['name_of_heritage_site'])}-{lang}.mp3"


# ------------------------------------------------------------ contributions
def cloudinary_configured() -> bool:
    return bool(settings.cloudinary_cloud_name and settings.cloudinary_api_key
                and settings.cloudinary_api_secret)


def store_media(data: bytes, filename: str, kind: str) -> dict:
    """Upload verified media to Cloudinary when configured, else local disk.

    Returns {url, public_id, storage}. Local fallback serves files under
    /contributions/files/<stored_name> (mounted in main.py).
    """
    suffix = Path(filename).suffix.lower() or (".mp4" if kind == "video" else ".jpg")
    if cloudinary_configured():
        import cloudinary
        import cloudinary.uploader
        cloudinary.config(
            cloud_name=settings.cloudinary_cloud_name,
            api_key=settings.cloudinary_api_key,
            api_secret=settings.cloudinary_api_secret,
            secure=True,
        )
        settings.contributions_dir.mkdir(parents=True, exist_ok=True)
        tmp = settings.contributions_dir / f"tmp-{uuid.uuid4().hex}{suffix}"
        tmp.write_bytes(data)
        try:
            res = cloudinary.uploader.upload(
                str(tmp), resource_type="auto", folder="heritage_contributions")
        finally:
            tmp.unlink(missing_ok=True)
        return {"url": res["secure_url"], "public_id": res["public_id"], "storage": "cloudinary"}
    settings.contributions_dir.mkdir(parents=True, exist_ok=True)
    stored_name = f"{uuid.uuid4().hex}{suffix}"
    (settings.contributions_dir / stored_name).write_bytes(data)
    return {"url": f"/contributions/files/{stored_name}", "public_id": stored_name, "storage": "local"}


def delete_media(stored: dict) -> None:
    try:
        if stored.get("storage") == "cloudinary":
            import cloudinary
            import cloudinary.uploader
            cloudinary.config(
                cloud_name=settings.cloudinary_cloud_name,
                api_key=settings.cloudinary_api_key,
                api_secret=settings.cloudinary_api_secret,
                secure=True,
            )
            cloudinary.uploader.destroy(stored.get("public_id", ""))
        elif stored.get("storage") == "local":
            (settings.contributions_dir / Path(stored.get("public_id", "")).name).unlink(missing_ok=True)
    except Exception:
        pass


def extract_video_frame(video_bytes: bytes, suffix: str) -> bytes:
    """First-second frame of an uploaded video, for blur/place checks."""
    settings.contributions_dir.mkdir(parents=True, exist_ok=True)
    tmp_in = settings.contributions_dir / f"vid-{uuid.uuid4().hex}{suffix}"
    tmp_out = settings.contributions_dir / f"frame-{uuid.uuid4().hex}.jpg"
    tmp_in.write_bytes(video_bytes)
    try:
        subprocess.run(
            ["ffmpeg", "-y", "-ss", "1", "-i", str(tmp_in), "-frames:v", "1", str(tmp_out)],
            check=True, capture_output=True, timeout=120)
        return tmp_out.read_bytes()
    finally:
        tmp_in.unlink(missing_ok=True)
        tmp_out.unlink(missing_ok=True)

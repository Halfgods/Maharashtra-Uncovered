import os
from pathlib import Path

from dotenv import load_dotenv

BASE_DIR = Path(__file__).resolve().parent.parent  # main/
PROJECT_ROOT = BASE_DIR.parent

for candidate in (BASE_DIR / ".env", PROJECT_ROOT / ".env", Path.cwd() / ".env"):
    if candidate.exists():
        load_dotenv(candidate)
        break


class Settings:
    mongodb_uri: str = os.getenv("MONGODB_URI", "")
    mongodb_db: str = os.getenv("MONGODB_DB", "")  # empty -> URI db or default below
    gnani_api_key: str = os.getenv("GNANI_API_KEY", "")
    gnani_llm_model: str = os.getenv("GNANI_LLM_MODEL", "evon-v3.5")
    gnani_tts_model: str = os.getenv("GNANI_TTS_MODEL", "timbre-v3.0")
    gnani_tts_voice: str = os.getenv("GNANI_TTS_VOICE", "Shivani")
    opencode_sidecar_url: str = os.getenv("OPENCODE_SIDECAR_URL", "http://127.0.0.1:4097")
    gemini_api_key: str = os.getenv("GEMINI_API_KEY", "")
    gemini_vision_model: str = os.getenv("GEMINI_VISION_MODEL", "gemini-3.5-flash-lite")
    smtp_host: str = os.getenv("SMTP_HOST", "smtp.gmail.com")
    smtp_port: int = int(os.getenv("SMTP_PORT", "587"))
    smtp_username: str = os.getenv("SMTP_USERNAME", "")
    smtp_password: str = os.getenv("SMTP_PASSWORD", "")
    smtp_from: str = os.getenv("SMTP_FROM", "") or os.getenv("SMTP_USERNAME", "")
    cloudinary_cloud_name: str = os.getenv("CLOUDINARY_CLOUD_NAME", "")
    cloudinary_api_key: str = os.getenv("CLOUDINARY_API_KEY", "")
    cloudinary_api_secret: str = os.getenv("CLOUDINARY_API_SECRET", "")
    data_file: Path = BASE_DIR / "data" / "heritage_sites.json"
    generated_dir: Path = BASE_DIR / "generated" / "stories"
    contributions_dir: Path = BASE_DIR / "generated" / "contributions"


settings = Settings()

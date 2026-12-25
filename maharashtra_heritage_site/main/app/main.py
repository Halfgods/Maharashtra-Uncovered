import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from . import database
from .config import settings
from .routes import router

logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(app: FastAPI):
    if database.ping():
        try:
            seeded = database.seed_if_empty()
            logger.info("mongo ok, seeded=%s records", seeded)
        except Exception as e:
            logger.warning("mongo seed failed: %s", e)
    else:
        logger.warning("mongo unreachable at startup (check MONGODB_URI in main/.env)")
    yield


app = FastAPI(title="Maharashtra Heritage Sites API", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"],
)
app.include_router(router)

# Local-storage fallback for contributions when Cloudinary is not configured
settings.contributions_dir.mkdir(parents=True, exist_ok=True)
app.mount("/contributions/files",
          StaticFiles(directory=settings.contributions_dir),
          name="contribution-files")

import json
from pathlib import Path

from pymongo import MongoClient
from pymongo.collection import Collection

from .config import settings

_client: MongoClient | None = None
DEFAULT_DB = "maharashtra_heritage"


def get_client() -> MongoClient:
    global _client
    if _client is None:
        _client = MongoClient(settings.mongodb_uri, serverSelectionTimeoutMS=15000)
    return _client


def get_db():
    client = get_client()
    if settings.mongodb_db:
        return client[settings.mongodb_db]
    try:
        return client.get_default_database()
    except Exception:
        return client[DEFAULT_DB]


def sites_collection() -> Collection:
    return get_db()["heritage_sites"]


def contributions_collection() -> Collection:
    return get_db()["contributions"]


def generation_jobs_collection() -> Collection:
    return get_db()["generation_jobs"]


def ping() -> bool:
    try:
        get_client().admin.command("ping")
        return True
    except Exception:
        return False


def seed_if_empty() -> int:
    """Insert JSON records into Mongo only when the collection is empty."""
    coll = sites_collection()
    if coll.estimated_document_count() > 0:
        return 0
    data = json.loads(Path(settings.data_file).read_text(encoding="utf-8"))
    if data:
        coll.insert_many(data)
    return len(data)


def serialize(doc: dict) -> dict:
    out = dict(doc)
    out["id"] = str(out.pop("_id"))
    return out

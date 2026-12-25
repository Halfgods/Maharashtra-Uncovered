"""Fully automatic contribution verification (no human check, no local models).

Pipeline per contribution:
1. Blur + resolution  -> OpenCV Laplacian variance, must be sharp & >=512px
2. Place match        -> EXIF GPS distance when available, else cloud vision
                         LLM (Gemini) judges whether the photo shows the
                         claimed site. Gnani Evon is text-only (verified:
                         it rejects image inputs with 400), so vision goes
                         through Gemini when GEMINI_API_KEY is configured.
3. Text relevance     -> Gnani LLM judges user text vs the claimed site

All must pass or the contribution is rejected and nothing is stored.
No local ML models: pure OpenCV/PIL + API calls, so deploys stay light.
"""
import base64
import io
import json
import math
import re

import httpx

# cv2/numpy/PIL are imported lazily inside the functions that need them so
# the app boots light on small hosts (e.g. Render free 512MB).


from .config import settings
from .gnani import GnaniError, chat

BLUR_MIN = 100.0        # Laplacian variance below this = blurry
MIN_DIMENSION = 512     # px, shorter side
GPS_PASS_KM = 5.0       # camera GPS within this of the site = place verified
GPS_FAIL_KM = 25.0      # beyond this = place rejected regardless


# ---------------------------------------------------------------- blur/size
def blur_and_size(image_bytes: bytes) -> dict:
    import cv2
    import numpy as np
    arr = np.frombuffer(image_bytes, dtype=np.uint8)
    img = cv2.imdecode(arr, cv2.IMREAD_COLOR)
    if img is None:
        raise ValueError("could not decode image")
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    h, w = gray.shape[:2]
    # Laplacian variance is resolution-dependent (a sharp 2880px upscale
    # scored 82 vs 3814 for the same 960px photo) — normalise size first.
    if max(w, h) > 1000:
        scale = 1000 / max(w, h)
        gray = cv2.resize(gray, (int(w * scale), int(h * scale)),
                          interpolation=cv2.INTER_AREA)
    score = float(cv2.Laplacian(gray, cv2.CV_64F).var())
    return {
        "blur_score": round(score, 1),
        "is_blurry": score < BLUR_MIN,
        "width": int(w),
        "height": int(h),
        "resolution_ok": min(w, h) >= MIN_DIMENSION,
    }


# ---------------------------------------------------------------- EXIF GPS
def _to_degrees(values, ref) -> float:
    def f(x):
        return float(x[0]) / float(x[1]) if hasattr(x, "__len__") else float(x)
    d, m, s = (f(values[0]), f(values[1]), f(values[2]))
    v = d + m / 60 + s / 3600
    return -v if ref in ("S", "W") else v


def exif_gps(image_bytes: bytes):
    try:
        from PIL import Image
        img = Image.open(io.BytesIO(image_bytes))
        exif = img.getexif()
        gps = {}
        try:
            gps = exif.get_ifd(0x8825)  # GPSInfoIFD (Pillow >= 8.2)
        except Exception:
            raw = exif._getexif() or {}
            gps = raw.get(34853, {}) or {}
        if not gps:
            return None
        lat = _to_degrees(gps[2], gps.get(1, "N"))
        lon = _to_degrees(gps[4], gps.get(3, "E"))
        return {"lat": lat, "lon": lon}
    except Exception:
        return None


def haversine_km(lat1, lon1, lat2, lon2) -> float:
    r = 6371.0
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp = math.radians(lat2 - lat1)
    dl = math.radians(lon2 - lon1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(math.sqrt(a))


# ---------------------------------------------------------------- vision place check
def _mime_of(image_bytes: bytes) -> str:
    if image_bytes[:3] == b"\xff\xd8\xff":
        return "image/jpeg"
    if image_bytes[:4] == b"\x89PNG":
        return "image/png"
    if image_bytes[:4] == b"RIFF":
        return "image/webp"
    return "image/jpeg"


def vision_place_check(image_bytes: bytes, claimed_name: str) -> dict:
    """Cloud vision LLM (Gemini) judges whether the photo shows the claimed site."""
    key = settings.gemini_api_key
    if not key:
        return {"source": "vision", "is_same_place": False,
                "error": "vision not configured: GEMINI_API_KEY missing in .env"}
    prompt = (
        f"Look at this photo. Is it a photo of '{claimed_name}' in Maharashtra, India? "
        'Answer ONLY JSON: {"is_same_place": true/false, "place_guess": "name of place in photo", '
        '"is_vulgar": true/false, "reason": "one short sentence"}. '
        "Be strict: a similar-looking fort, cave or temple is NOT the same place. "
        "is_vulgar must be true if the image contains nudity, sexual or obscene/vulgar content."
    )
    payload = {
        "contents": [{
            "parts": [
                {"text": prompt},
                {"inline_data": {"mime_type": _mime_of(image_bytes),
                                 "data": base64.b64encode(image_bytes).decode()}},
            ]
        }],
        "generationConfig": {"temperature": 0, "responseMimeType": "application/json"},
    }
    models = [settings.gemini_vision_model, "gemini-3.5-flash-lite", "gemini-flash-latest"]
    last_err = ""
    for model in dict.fromkeys(models):
        try:
            r = httpx.post(
                f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent",
                params={"key": key}, json=payload, timeout=90)
        except httpx.HTTPError as e:
            return {"source": "vision", "is_same_place": False, "error": str(e)[:200]}
        if r.status_code in (404, 503):  # model retired / temporarily overloaded -> try next
            last_err = f"{model} HTTP {r.status_code}"
            continue
        if r.status_code != 200:
            return {"source": "vision", "is_same_place": False,
                    "error": f"vision HTTP {r.status_code}: {r.text[:200]}"}
        try:
            cand = r.json()["candidates"][0]["content"]["parts"][0]["text"]
            data = json.loads(cand)
        except Exception as e:
            return {"source": "vision", "is_same_place": False, "error": f"unparsable vision reply: {e}"}
        return {
            "source": "vision",
            "is_same_place": bool(data.get("is_same_place")),
            "is_vulgar": bool(data.get("is_vulgar")),
            "place_guess": str(data.get("place_guess", ""))[:120],
            "reason": str(data.get("reason", ""))[:200],
        }
    return {"source": "vision", "is_same_place": False, "error": last_err or "no model worked"}


# ---------------------------------------------------------------- text relevance
# Deterministic abusive-word gate (LLM alone missed abuse in live testing).
ABUSIVE_WORDS = {
    # Hindi/Hinglish abuses (roman + english profanity)
    "chutiya", "chutiye", "chutia", "madarchod", "bhenchod", "behenchod",
    "bhosdike", "bhosdika", "harami", "kamine", "kamina", "ullu", "bewakoof",
    "bakwaas", "gand", "gandu", "lund", "chod", "chut", "fuck", "fucker",
    "fucking", "bitch", "bastard", "asshole", "motherfucker", "sala", "saala",
    "raand", "randi", "hijra",
}


def local_abuse_scan(text: str) -> dict:
    tokens = set(re.findall(r"[^\W\d_]+", (text or "").lower(), flags=re.UNICODE))
    found = sorted(tokens & ABUSIVE_WORDS)
    return {"has_abuse": bool(found), "found_words": found}


def experience_units(text: str) -> tuple[int, int]:
    """(non-empty line count, sentence count) for the 5-10 line rule."""
    lines = [ln for ln in (text or "").splitlines() if ln.strip()]
    sentences = [s for s in re.split(r"[.!?।]+", text or "") if s.strip()]
    return len(lines), len(sentences)


def text_relevance(site: dict, user_text: str) -> dict:
    system = (
        "You judge a short visitor-contribution text (the visitor's personal experience of a "
        "heritage site: memories, feelings, tips, observations). It does NOT need facts. "
        'Answer ONLY JSON: {"relevant": true/false, "has_abuse": true/false, "reason": "..."}. '
        "relevant=false ONLY if: spam/ads, unrelated topic, or clearly about a different place. "
        "has_abuse=true if the text contains abusive/profane/vulgar/hateful words or insults "
        "(in any language, including Hinglish/Hindi abuses). Mild informal language is fine."
    )
    user = (
        f"Heritage site: {site.get('name_of_heritage_site')} "
        f"(category: {site.get('category')}, Maharashtra, India).\n"
        f"User text: \"{user_text[:1500]}\""
    )
    msg = chat([{"role": "system", "content": system}, {"role": "user", "content": user}],
               max_tokens=300, json_mode=True)
    text = (msg.get("content") or "").strip()
    text = re.sub(r"^```(?:json)?\s*|\s*```$", "", text)
    data = json.loads(text)
    return {
        "relevant": bool(data.get("relevant")),
        "has_abuse": bool(data.get("has_abuse")),
        "reason": str(data.get("reason", ""))[:200],
    }


# ---------------------------------------------------------------- full pipeline
def verify_contribution(site: dict, image_bytes: bytes, user_text: str,
                        all_site_names: list[str] | None = None) -> dict:
    """Run all AI checks. Returns {checks..., passed: bool, failed: [names]}.

    Checks: blur/resolution, place (EXIF GPS when present, else Gemini
    vision), image vulgarity (Gemini), text relevance + abuse (Gnani LLM).
    No user-location input: people contribute from home after visiting.
    """
    checks: dict = {}
    failed: list[str] = []
    site_lat = float(site["lat"]) if site.get("lat") is not None else None
    site_lon = float(site["lon"]) if site.get("lon") is not None else None

    q = blur_and_size(image_bytes)
    checks.update(q)
    if q["is_blurry"]:
        failed.append("blurry")
    if not q["resolution_ok"]:
        failed.append("low_resolution")

    # Experience length is informational only (user removed the 5-10 line
    # gate on 2026-12-22; file size is limited instead, see routes.py).
    lines, sentences = experience_units(user_text)
    units = lines if lines > 1 else sentences
    checks["experience"] = {"lines": lines, "sentences": sentences, "units": units}

    # Place: EXIF GPS, then app-user GPS, then (always, for vulgarity) vision.
    gps = exif_gps(image_bytes)
    exif_pass = gps_far = False
    if gps and site_lat is not None:
        dist = haversine_km(gps["lat"], gps["lon"], site_lat, site_lon)
        checks["exif_gps"] = {"lat": gps["lat"], "lon": gps["lon"], "distance_km": round(dist, 2)}
        exif_pass = dist <= GPS_PASS_KM
        gps_far = dist > GPS_FAIL_KM
    vision = vision_place_check(image_bytes, site["name_of_heritage_site"])
    place_ok = exif_pass or bool(vision.get("is_same_place"))
    if gps_far:
        # EXIF proves the photo was TAKEN far from the claimed site — hard
        # fail (strongest signal; user can re-upload without EXIF for a
        # legitimate far-viewpoint photo and let vision judge it).
        place_ok = False
    checks["place"] = {
        "is_same_place": place_ok,
        "exif_pass": exif_pass,
        "vision": vision,
    }
    if not place_ok:
        failed.append("place_mismatch")
    checks["is_vulgar"] = vision.get("is_vulgar")
    if vision.get("is_vulgar"):
        failed.append("vulgar_image")

    # Text relevance + abuse via Gnani LLM
    try:
        rel = text_relevance(site, user_text)
    except (GnaniError, Exception) as e:
        rel = {"relevant": False, "has_abuse": False, "reason": f"check failed: {e}"[:200]}
    checks["text"] = rel
    if not rel.get("relevant"):
        failed.append("text_irrelevant")
    abuse_local = local_abuse_scan(user_text)
    checks["abuse_scan"] = abuse_local
    if abuse_local["has_abuse"] or rel.get("has_abuse"):
        failed.append("abusive_text")

    checks["passed"] = not failed
    checks["failed"] = failed
    return checks

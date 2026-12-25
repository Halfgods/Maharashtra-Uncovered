import json
import re
import urllib.error
import urllib.parse
import urllib.request

import httpx

from .config import settings

LLM_URL = "https://api.vachana.ai/v1/chat/completions"
TTS_URL = "https://api.vachana.ai/api/v1/tts/inference"

LANG_CODES = {"en": "en-IN", "hi": "hi-IN", "mr": "mr-IN"}
LANG_NAMES = {"en": "English", "hi": "Hindi", "mr": "Marathi"}

# Audio tags supported by Gnani Timbre v3.0 (docs.gnani.ai TTS audio tags)
EMOTION_TAGS = [
    "<excited>", "<whispers>", "<laugh>", "<giggle>", "<pauses>",
    "<sigh>", "<slow>", "<shouting>", "<sniffles>", "<yawns>",
]


class GnaniError(Exception):
    def __init__(self, status: int, body: str):
        super().__init__(f"Gnani HTTP {status}: {body[:200]}")
        self.status = status
        self.body = body


def _headers() -> dict:
    return {"X-API-Key-ID": settings.gnani_api_key, "Content-Type": "application/json"}


def chat(messages: list[dict], max_tokens: int = 1200, use_web_search: bool = False,
         json_mode: bool = False, tools: list[dict] | None = None,
         tool_choice: str | dict | None = None) -> dict:
    """One Gnani chat-completion call. Returns the full choice/message dict."""
    body: dict = {
        "model": settings.gnani_llm_model,
        "messages": messages,
        "temperature": 0.7,
        "max_tokens": max_tokens,
        "reasoning_effort": "none",
    }
    if use_web_search:
        body["tools"] = [{"type": "web_search"}]
        body["tool_choice"] = "auto"
    if tools:
        body["tools"] = tools
    if tool_choice is not None:
        body["tool_choice"] = tool_choice
    if json_mode:
        body["response_format"] = {"type": "json_object"}
    try:
        r = httpx.post(LLM_URL, headers=_headers(), json=body, timeout=120)
    except httpx.HTTPError as e:
        raise GnaniError(0, str(e)) from e
    if r.status_code != 200:
        raise GnaniError(r.status_code, r.text)
    data = r.json()
    return data["choices"][0]["message"]


def _collect_urls(obj, out: list[str]):
    if isinstance(obj, dict):
        for k, v in obj.items():
            if k == "url" and isinstance(v, str) and v.startswith("http"):
                out.append(v)
            else:
                _collect_urls(v, out)
    elif isinstance(obj, list):
        for v in obj:
            _collect_urls(v, out)


def chat_with_server_tools(messages: list[dict], execute_tool, tool_defs: list[dict],
                           max_tokens: int = 1500, max_rounds: int = 4):
    """Gnani function-tool loop with OUR server-side tools (no quota).

    First round forces a tool call (tool_choice='required' works with
    function tools, unlike the built-in web_search). Returns
    (final_message, collected_source_urls).
    """
    convo = list(messages)
    collected: list[str] = []
    message = None
    # Gnani rejects tool_choice="required" with >1 tool (verified live):
    # force tools one-by-one by name first, then let the model decide.
    force_order = [d["function"]["name"] for d in tool_defs if d.get("function", {}).get("name")]
    for rnd in range(max_rounds + 1):
        if rnd < len(force_order):
            tc = {"type": "function", "function": {"name": force_order[rnd]}}
        else:
            tc = "auto"
        message = chat(convo, max_tokens=max_tokens, tools=tool_defs, tool_choice=tc)
        calls = [c for c in (message.get("tool_calls") or []) if c.get("function")]
        if not calls:
            break
        convo.append({
            "role": "assistant",
            "content": message.get("content"),
            "tool_calls": [
                {"id": c.get("id"), "type": "function",
                 "function": {"name": c["function"].get("name", ""),
                              "arguments": c["function"].get("arguments", "{}")}}
                for c in calls
            ],
        })
        for call in calls:
            fn = call["function"]
            result = execute_tool(fn.get("name", ""), fn.get("arguments", "{}"))
            try:
                _collect_urls(json.loads(result), collected)
            except Exception:
                pass
            convo.append({"role": "tool", "tool_call_id": call.get("id"), "content": result})
    else:
        # Rounds exhausted with pending tool results -> force a final answer
        message = chat(convo, max_tokens=max_tokens, tools=tool_defs, tool_choice="none")
    # dedupe, keep order
    seen, uniq = set(), []
    for u in collected:
        if u not in seen:
            seen.add(u)
            uniq.append(u)
    return message, uniq


def _extract_urls(obj, out: list[str]):
    if isinstance(obj, dict):
        for k, v in obj.items():
            if k in ("url", "link", "href") and isinstance(v, str) and v.startswith("http"):
                out.append(v)
            else:
                _extract_urls(v, out)
    elif isinstance(obj, list):
        for v in obj:
            _extract_urls(v, out)


def web_search_urls(message: dict) -> list[str]:
    urls: list[str] = []
    _extract_urls(message.get("web_search"), urls)
    if not urls:
        _extract_urls(message.get("tool_calls"), urls)
    seen, uniq = set(), []
    for u in urls:
        if u not in seen:
            seen.add(u)
            uniq.append(u)
    return uniq


def verify_url(url: str) -> bool:
    # Use urllib, not httpx: en.wikipedia.org/thumb.wikimedia.org 403 httpx
    # (TLS fingerprinting) while urllib/curl get 200. Also avoid HEAD — many
    # sites reject it. Judge by status only, read a few bytes and stop.
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(req, timeout=15) as r:
            r.read(512)
            return 200 <= r.status < 400
    except urllib.error.HTTPError as e:
        return 200 <= e.code < 400
    except Exception:
        return False


def web_search_sources(message: dict) -> list[tuple[str, str]]:
    """(title, url) pairs from Gnani web_search sources, in order."""
    ws = message.get("web_search") or {}
    out = []
    for s in ws.get("sources", []) if isinstance(ws, dict) else []:
        if isinstance(s, dict) and s.get("url"):
            out.append((s.get("title") or "", s["url"]))
    return out


def wikipedia_link(site_name: str) -> str | None:
    """Fallback verified link: top Wikipedia article for the site, checked."""
    try:
        qs = urllib.parse.urlencode({"action": "query", "list": "search",
                                     "srsearch": site_name, "srlimit": 1, "format": "json"})
        req = urllib.request.Request(f"https://en.wikipedia.org/w/api.php?{qs}",
                                     headers={"User-Agent": "HeritageSitesProject/1.0"})
        with urllib.request.urlopen(req, timeout=20) as r:
            hits = json.loads(r.read()).get("query", {}).get("search", [])
        if not hits:
            return None
        title = hits[0]["title"].replace(" ", "_")
        url = f"https://en.wikipedia.org/wiki/{title}"
        return url if verify_url(url) else None
    except Exception:
        return None


def _parse_json_content(content: str) -> dict:
    import json
    text = (content or "").strip()
    text = re.sub(r"^```(?:json)?\s*|\s*```$", "", text)
    try:
        return json.loads(text)
    except Exception:
        start, end = text.find("{"), text.rfind("}")
        if start != -1 and end > start:
            return json.loads(text[start:end + 1])
        raise


def fact_for_site(site: dict | None, lang: str = "en", question: str | None = None) -> dict:
    """Chatbot-style fact answer: {response: markdown, source_link: [...], source: "ai model"}.

    The model must call our SERVER-SIDE tools first (search_heritage_site ->
    MongoDB, web_search -> DuckDuckGo/Wikipedia, see tools.py), so factual
    grounding does not depend on Gnani's built-in web_search (free keys:
    only 10/day, and tool_choice="required" is rejected for it — both
    verified live). Tool-loop failures fall back to a plain chat call;
    source links are URL-verified before being returned.
    """
    lang_name = LANG_NAMES.get(lang, "English")
    site_name = site.get("name_of_heritage_site") if site else "the heritage site in the question"
    system = (
        "You are a helpful heritage chatbot for Maharashtra tourism. "
        "Always use your tools BEFORE answering: first search_heritage_site to find the site, "
        "then web_search to verify facts, and ground your answer in the tool results. "
        "Answer in Markdown: a short intro paragraph, then key points as bullet points. "
        "Keep it accurate, friendly and not too long."
    )
    # The explicit `lang` always wins over question/search language (a Hindi
    # search result once dragged an English answer into Hindi). Accuracy:
    # verify WHO did WHAT to WHOM / WHERE / WHEN in tool results before
    # stating it, and correct false premises instead of agreeing.
    system += (
        f" Write the ENTIRE answer ONLY in {lang_name} (lang={lang}), even if the question "
        "or search results are in Hindi/Hinglish. Do not use Devanagari unless lang is hi. "
        "Do not invent facts: verify who did what to whom, where and when, against the tool "
        "results, and prefer reliable sources (official sites, encyclopaedias, books). "
        "If the user's question contains a false premise, gently correct it with the facts "
        "instead of agreeing with it."
    )
    if question:
        system += (
            " The user asked a specific question — answer THAT question directly and first "
            "(e.g. who built it and when, if asked)."
        )
    if site:
        user = (
            f"Heritage site: {site_name} "
            f"(category: {site.get('category')}, Maharashtra, India; "
            f"lat {site.get('lat')}, lon {site.get('lon')}). "
        )
    else:
        user = f"Heritage site: {site_name} (Maharashtra, India). "
    user += f"User question: \"{question}\"" if question else "Tell me about this heritage site: its detail and interesting facts."
    messages = [{"role": "system", "content": system}, {"role": "user", "content": user}]

    # Server-side tools (our DB + free web search): no Gnani quota involved.
    # Fallback: plain chat without tools if the tool loop fails for any reason.
    tool_urls: list[str] = []
    try:
        from .tools import TOOL_DEFS, execute_tool
        message, tool_urls = chat_with_server_tools(messages, execute_tool, TOOL_DEFS,
                                                    max_tokens=1500)
    except Exception:
        message = chat(messages, max_tokens=1500, use_web_search=False, json_mode=False)
    response_md = (message.get("content") or "").strip()

    source_link: list[str] = []
    for url in tool_urls + [u for _t, u in web_search_sources(message)]:
        if url not in source_link and verify_url(url):
            source_link.append(url)
        if len(source_link) >= 3:
            break
    if not source_link:
        for url in web_search_urls(message):
            if verify_url(url):
                source_link.append(url)
            if len(source_link) >= 3:
                break
    if not source_link and site:
        wiki = wikipedia_link(site_name)
        if wiki:
            source_link.append(wiki)

    return {"response": response_md, "source_link": source_link, "source": "ai model"}


def story_for_site(site: dict, lang: str = "en") -> str:
    lang_name = LANG_NAMES.get(lang, "English")
    system = (
        "You are a warm storyteller narrating heritage stories aloud. "
        f"Write in {lang_name}. Output ONLY the story text, no title, no markdown. "
        "Duration: about 180-240 words, suitable to read aloud. "
        "Insert Gnani audio/emotion tags inline at natural moments, using ONLY these tags: "
        + ", ".join(EMOTION_TAGS)
        + ". MANDATORY: include at least 5 of these tags spread across the story, "
          "placed right before the sentences they colour. Tags are standalone inline markers "
          "(for example: '<pauses> Look at these 500-year-old walls. <excited> Can you feel it?'); "
          "never use closing tags like </excited>. Never explain the tags."
    )
    user = (
        f"Tell a moving guided-tour story about {site.get('name_of_heritage_site')} "
        f"in Maharashtra (category: {site.get('category')}). Make listeners feel the place: "
        "what it is, who built it, one dramatic moment from its past, and why it matters today."
    )
    message = chat([{"role": "system", "content": system}, {"role": "user", "content": user}],
                   max_tokens=1200)
    text = (message.get("content") or "").strip()
    # Guarantee emotion tags: the LLM often ignores the instruction, so if
    # fewer than 4 tags are present, sprinkle Gnani tags at sentence starts.
    tag_re = r"<(excited|whispers|laugh|giggle|pauses|sigh|slow|shouting|sniffles|yawns)>"
    if len(re.findall(tag_re, text)) < 4:
        sentences = [s.strip() for s in re.split(r"(?<=[.!?])\s+", text.replace("\n", " ")) if s.strip()]
        sprinkle = ["<excited>", "<pauses>", "<whispers>", "<sigh>", "<slow>", "<pauses>"]
        out, ti = [], 0
        for i, sent in enumerate(sentences):
            if i % 2 == 0 and ti < len(sprinkle) and not re.match(tag_re, sent):
                out.append(f"{sprinkle[ti]} {sent}")
                ti += 1
            else:
                out.append(sent)
        text = " ".join(out)
    # Gnani TTS REST limit is 2048 chars — stay safely under, cut at a sentence end.
    if len(text) > 1900:
        cut = text[:1900]
        dot = max(cut.rfind(". "), cut.rfind("! "), cut.rfind("? "))
        text = cut[:dot + 1] if dot > 800 else cut
    return text


def tts_synthesize(text: str, voice: str | None = None, lang: str = "en") -> bytes:
    """Gnani Timbre TTS -> MP3 bytes. Raises GnaniError on HTTP errors (e.g. 403 scope)."""
    body = {
        "text": text,
        "voice": voice or settings.gnani_tts_voice,
        "model": settings.gnani_tts_model,
        "language": LANG_CODES.get(lang, "en-IN"),
        "audio_config": {"sample_rate": 24000, "container": "mp3", "bitrate": "128k"},
    }
    try:
        r = httpx.post(TTS_URL, headers=_headers(), json=body, timeout=180)
    except httpx.HTTPError as e:
        raise GnaniError(0, str(e)) from e
    if r.status_code != 200:
        raise GnaniError(r.status_code, r.text)
    return r.content

"""Server-side tools the Gnani LLM can call during /fact answers.

Provided so factual grounding does not depend on Gnani's built-in
web_search (free keys: only 10 searches/day, verified live). Tools:
- search_heritage_site: our MongoDB site records
- web_search: DuckDuckGo Lite (no key), Wikipedia API as fallback
"""
import html
import json
import re
import urllib.parse
import urllib.request

from . import database

TOOL_DEFS = [
    {
        "type": "function",
        "function": {
            "name": "search_heritage_site",
            "description": "Search the Maharashtra heritage sites database by place name or keyword. Returns matching sites with category, coordinates and links.",
            "parameters": {
                "type": "object",
                "properties": {"query": {"type": "string", "description": "place name or keyword, e.g. Ajanta Caves"}},
                "required": ["query"],
            },
        },
    },
    {
        "type": "function",
        "function": {
            "name": "web_search",
            "description": "Search the web for factual information about a heritage site, its history, builder or dates. Returns titles, URLs and snippets.",
            "parameters": {
                "type": "object",
                "properties": {"query": {"type": "string", "description": "search query"}},
                "required": ["query"],
            },
        },
    },
]

_STOP = {"fort", "temple", "caves", "cave", "maharashtra", "india", "the", "of", "and"}


def _core_tokens(name: str) -> list[str]:
    return [t for t in re.findall(r"[a-z0-9]+", name.lower()) if len(t) >= 3 and t not in _STOP]


def search_heritage_site(query: str) -> list[dict]:
    coll = database.sites_collection()
    qtokens = set(re.findall(r"[a-z0-9]+", (query or "").lower()))
    scored = []
    for d in coll.find({}, {"name_of_heritage_site": 1, "category": 1, "lat": 1, "lon": 1,
                            "image_url": 1, "yt_video": 1, "past_img": 1, "3d_model": 1}):
        name = d["name_of_heritage_site"]
        core = _core_tokens(name)
        hits = sum(1 for t in core if t in qtokens)
        if core and hits == len(core):
            scored.append((hits, len(name), d))
        elif name.lower() in (query or "").lower():
            scored.append((99, len(name), d))
    scored.sort(key=lambda x: (x[0], x[1]), reverse=True)
    out = []
    for _hits, _ln, d in scored[:5]:
        item = database.serialize(d)
        item["name"] = item.pop("name_of_heritage_site")
        out.append(item)
    return out


def _ddg_search(query: str, limit: int = 5) -> list[dict]:
    url = "https://lite.duckduckgo.com/lite/?" + urllib.parse.urlencode({"q": query})
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=25) as r:
        page = r.read().decode("utf-8", "ignore")
    anchors = re.findall(r'href="([^"]*uddg=[^"]+)"[^>]*>(.*?)</a>', page, re.S)
    snippets = re.findall(r"class=.result-snippet.>(.*?)</td>", page, re.S)
    results = []
    for i, (href, title_html) in enumerate(anchors[:limit]):
        m = re.search(r"uddg=([^&]+)", href)
        if not m:
            continue
        real_url = urllib.parse.unquote(m.group(1))
        title = html.unescape(re.sub(r"<[^>]+>", " ", title_html)).strip()
        snippet = ""
        if i < len(snippets):
            snippet = html.unescape(re.sub(r"<[^>]+>", " ", snippets[i])).strip()
        results.append({"title": title, "url": real_url, "snippet": snippet[:300]})
    return results


def _wiki_search(query: str, limit: int = 5) -> list[dict]:
    qs = urllib.parse.urlencode({"action": "query", "list": "search", "srsearch": query,
                                 "srlimit": limit, "format": "json"})
    req = urllib.request.Request(f"https://en.wikipedia.org/w/api.php?{qs}",
                                 headers={"User-Agent": "HeritageSitesProject/1.0"})
    with urllib.request.urlopen(req, timeout=25) as r:
        hits = json.loads(r.read()).get("query", {}).get("search", [])
    out = []
    for h in hits:
        title = h.get("title", "")
        snippet = html.unescape(re.sub(r"<[^>]+>", " ", h.get("snippet", ""))).strip()
        out.append({"title": title,
                    "url": "https://en.wikipedia.org/wiki/" + title.replace(" ", "_"),
                    "snippet": snippet[:300]})
    return out


def web_search(query: str) -> list[dict]:
    try:
        results = _ddg_search(query)
        if results:
            return results
    except Exception:
        pass
    return _wiki_search(query)


def search_reference_images(site_name: str, limit: int = 3) -> list[str]:
    """Fetch reference photo URLs for a site from Wikimedia Commons (via the
    en.wikipedia API file search + imageinfo, since commons.wikimedia.org
    itself is unreachable from this machine). Returns thumb URLs."""
    qs = urllib.parse.urlencode({"action": "query", "list": "search", "srsearch": site_name,
                                 "srnamespace": 6, "srlimit": 10, "format": "json"})
    req = urllib.request.Request(f"https://en.wikipedia.org/w/api.php?{qs}",
                                 headers={"User-Agent": "HeritageSitesProject/1.0"})
    with urllib.request.urlopen(req, timeout=25) as r:
        hits = json.loads(r.read()).get("query", {}).get("search", [])
    titles = [h["title"] for h in hits if h.get("title", "").lower().endswith((".jpg", ".jpeg", ".png"))][:limit * 2]
    if not titles:
        return []
    qs = urllib.parse.urlencode({"action": "query", "titles": "|".join(titles),
                                 "prop": "imageinfo", "iiprop": "url", "iiurlwidth": 1024,
                                 "format": "json"})
    req = urllib.request.Request(f"https://en.wikipedia.org/w/api.php?{qs}",
                                 headers={"User-Agent": "HeritageSitesProject/1.0"})
    with urllib.request.urlopen(req, timeout=25) as r:
        pages = json.loads(r.read()).get("query", {}).get("pages", {})
    urls = []
    for p in pages.values():
        ii = (p.get("imageinfo") or [{}])[0]
        u = (ii.get("thumburl") or ii.get("url") or "").split("?")[0]
        u = u.replace("thumb.wikimedia.org", "upload.wikimedia.org")  # thumb host 403s python clients
        if u.startswith("http"):
            urls.append(u)
    return urls[:limit]


def execute_tool(name: str, arguments) -> str:
    if isinstance(arguments, str):
        try:
            args = json.loads(arguments) if arguments.strip() else {}
        except Exception:
            args = {"query": arguments}
    elif isinstance(arguments, dict):
        args = arguments
    else:
        args = {}
    query = str(args.get("query", ""))
    try:
        if name == "search_heritage_site":
            result = search_heritage_site(query)
        elif name == "web_search":
            result = web_search(query)
        else:
            result = {"error": f"unknown tool: {name}"}
    except Exception as e:
        result = {"error": f"{type(e).__name__}: {str(e)[:200]}"}
    return json.dumps(result, ensure_ascii=False)

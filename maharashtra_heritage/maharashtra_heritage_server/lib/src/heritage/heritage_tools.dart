import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Server-side tools the Gnani LLM can call during /fact answers.
/// Dart port of Python `tools.py`: DB search (PostgreSQL here) + web search
/// (Wikipedia API; DuckDuckGo Lite scraping skipped in favour of the
/// reliable API).
abstract final class HeritageTools {
  static const stopTokens = {
    'fort',
    'temple',
    'caves',
    'cave',
    'maharashtra',
    'india',
    'the',
    'of',
    'and',
  };

  static final toolDefs = <Map<String, dynamic>>[
    {
      'type': 'function',
      'function': {
        'name': 'search_heritage_site',
        'description':
            'Search the Maharashtra heritage sites database by place name or keyword. Returns matching sites with category, coordinates and links.',
        'parameters': {
          'type': 'object',
          'properties': {
            'query': {
              'type': 'string',
              'description': 'place name or keyword, e.g. Ajanta Caves',
            },
          },
          'required': ['query'],
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'web_search',
        'description':
            'Search the web for factual information about a heritage site, its history, builder or dates. Returns titles, URLs and snippets.',
        'parameters': {
          'type': 'object',
          'properties': {
            'query': {'type': 'string', 'description': 'search query'},
          },
          'required': ['query'],
        },
      },
    },
  ];

  static List<String> coreTokens(String name) {
    return RegExp(r'[a-z0-9]+')
        .allMatches(name.toLowerCase())
        .map((m) => m.group(0)!)
        .where((t) => t.length >= 3 && !stopTokens.contains(t))
        .toList();
  }

  static Set<String> queryTokens(String query) {
    return RegExp(
      r'[a-z0-9]+',
    ).allMatches(query.toLowerCase()).map((m) => m.group(0)!).toSet();
  }

  /// Find the DB site whose distinctive name tokens all appear in [query].
  /// Returns null when nothing matches (port of `detect_site_from_query`).
  static Future<HeritageSite?> detectSite(
    Session session,
    String query,
  ) async {
    final qtokens = queryTokens(query);
    final sites = await HeritageSite.db.find(session);
    HeritageSite? best;
    var bestCore = 0;
    var bestLen = 0;
    for (final s in sites) {
      final core = coreTokens(s.name);
      if (core.isNotEmpty && core.every(qtokens.contains)) {
        final scoreLen = s.name.length;
        if (core.length > bestCore ||
            (core.length == bestCore && scoreLen > bestLen)) {
          best = s;
          bestCore = core.length;
          bestLen = scoreLen;
        }
      }
    }
    return best;
  }

  static Future<List<Map<String, dynamic>>> searchHeritageSite(
    Session session,
    String query,
  ) async {
    final qtokens = queryTokens(query);
    final sites = await HeritageSite.db.find(session);
    final scored = <(int, int, HeritageSite)>[];
    for (final s in sites) {
      final core = coreTokens(s.name);
      final hits = core.where(qtokens.contains).length;
      if (core.isNotEmpty && hits == core.length) {
        scored.add((hits, s.name.length, s));
      } else if (query.isNotEmpty &&
          s.name.toLowerCase().contains(query.toLowerCase())) {
        scored.add((99, s.name.length, s));
      }
    }
    scored.sort((a, b) {
      final byHits = b.$1.compareTo(a.$1);
      return byHits != 0 ? byHits : b.$2.compareTo(a.$2);
    });
    return [
      for (final e in scored.take(5))
        {
          'id': e.$3.id,
          'name': e.$3.name,
          'lat': e.$3.lat,
          'lon': e.$3.lon,
          'category': e.$3.category,
          'image_url': e.$3.imageUrl,
          'yt_video': e.$3.ytVideo,
          'past_img': e.$3.pastImg,
          '3d_model': e.$3.sketchfabModel,
        },
    ];
  }

  static String _stripTags(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Wikipedia API search (reliable; replaces DuckDuckGo Lite scraping).
  static Future<List<Map<String, dynamic>>> webSearch(
    String query, {
    int limit = 5,
  }) async {
    final uri = Uri.parse('https://en.wikipedia.org/w/api.php').replace(
      queryParameters: {
        'action': 'query',
        'list': 'search',
        'srsearch': query,
        'srlimit': '$limit',
        'format': 'json',
      },
    );
    final res = await http
        .get(uri, headers: {'User-Agent': 'HeritageSitesProject/1.0'})
        .timeout(const Duration(seconds: 25));
    if (res.statusCode != 200) return [];
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final hits = ((data['query'] as Map?)?['search'] as List?) ?? const [];
    return [
      for (final h in hits)
        if (h is Map && h['title'] != null)
          {
            'title': h['title'],
            'url':
                'https://en.wikipedia.org/wiki/${(h['title'] as String).replaceAll(' ', '_')}',
            'snippet': _stripTags('${h['snippet'] ?? ''}').length > 300
                ? _stripTags('${h['snippet'] ?? ''}').substring(0, 300)
                : _stripTags('${h['snippet'] ?? ''}'),
          },
    ];
  }

  /// Top Wikipedia article URL for a site name, if one exists.
  static Future<String?> wikipediaLink(String siteName) async {
    try {
      final results = await webSearch(siteName, limit: 1);
      if (results.isEmpty) return null;
      return results.first['url'] as String;
    } catch (_) {
      return null;
    }
  }

  /// Execute a tool call by name; returns a JSON string (LLM tool result).
  static Future<String> executeTool(
    Session session,
    String name,
    String arguments,
  ) async {
    String query = '';
    try {
      final args = arguments.trim().isEmpty
          ? <String, dynamic>{}
          : jsonDecode(arguments) as Map<String, dynamic>;
      query = '${args['query'] ?? ''}';
    } catch (_) {
      query = arguments;
    }
    try {
      final Object result;
      if (name == 'search_heritage_site') {
        result = await searchHeritageSite(session, query);
      } else if (name == 'web_search') {
        result = await webSearch(query);
      } else {
        result = {'error': 'unknown tool: $name'};
      }
      return jsonEncode(result);
    } catch (e) {
      return jsonEncode({'error': '$e'});
    }
  }
}

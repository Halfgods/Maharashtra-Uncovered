import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'gnani_service.dart';
import 'heritage_tools.dart';

/// Fact chatbot — Dart port of FastAPI `GET /fact?query=&lang=`.
/// Returns {response (markdown), sourceLinks, source: "ai model"}.
class FactEndpoint extends Endpoint {
  Future<FactResult> answer(
    Session session, {
    String? query,
    String lang = 'en',
  }) async {
    final effectiveQuery = (query ?? '').trim();
    final String langName = GnaniService.langNames[lang] ?? 'English';

    HeritageSite? site;
    if (effectiveQuery.isNotEmpty) {
      site = await HeritageTools.detectSite(session, effectiveQuery);
    }
    site ??= await _anySite(session);
    if (site == null) {
      throw Exception('no heritage sites in database (run places.seedIfEmpty)');
    }

    var system =
        'You are a helpful heritage chatbot for Maharashtra '
        'tourism. Always use your tools BEFORE answering: first '
        'search_heritage_site to find the site, then web_search to verify '
        'facts, and ground your answer in the tool results. Answer in '
        'Markdown: a short intro paragraph, then key points as bullet '
        'points. Keep it accurate, friendly and not too long.';
    // The explicit `lang` always wins over question/search language, and
    // who-did-what-to-whom must be verified against tool results (both are
    // hard-won lessons from the Python version).
    system +=
        ' Write the ENTIRE answer ONLY in $langName (lang=$lang), '
        'even if the question or search results are in Hindi/Hinglish. '
        'Do not use Devanagari unless lang is hi. Do not invent facts: '
        'verify who did what to whom, where and when, against the tool '
        'results, and prefer reliable sources (official sites, '
        'encyclopaedias, books). If the user\'s question contains a false '
        'premise, gently correct it with the facts instead of agreeing '
        'with it.';
    if (effectiveQuery.isNotEmpty) {
      system +=
          ' The user asked a specific question — answer THAT '
          'question directly and first (e.g. who built it and when, if '
          'asked).';
    }
    var user =
        'Heritage site: ${site.name} (category: ${site.category}, '
        'Maharashtra, India; lat ${site.lat}, lon ${site.lon}). ';
    user += effectiveQuery.isNotEmpty
        ? 'User question: "$effectiveQuery"'
        : 'Tell me about this heritage site: its detail and interesting facts.';

    final messages = <Map<String, dynamic>>[
      {'role': 'system', 'content': system},
      {'role': 'user', 'content': user},
    ];

    Map<String, dynamic> message;
    var toolUrls = <String>[];
    try {
      final res = await GnaniService.chatWithServerTools(
        messages,
        (name, args) => HeritageTools.executeTool(session, name, args),
        HeritageTools.toolDefs,
        maxTokens: 1500,
      );
      message = res.message;
      toolUrls = res.urls;
    } catch (_) {
      // Fallback: plain chat without tools (Python behaviour).
      message = await GnaniService.chat(messages, maxTokens: 1500);
    }
    final responseMd = (message['content'] as String? ?? '').trim();

    final sourceLinks = <String>[];
    for (final url in toolUrls) {
      if (!sourceLinks.contains(url) && await _verifyUrl(url)) {
        sourceLinks.add(url);
      }
      if (sourceLinks.length >= 3) break;
    }
    if (sourceLinks.isEmpty) {
      final wiki = await HeritageTools.wikipediaLink(site.name);
      if (wiki != null) sourceLinks.add(wiki);
    }

    return FactResult(
      response: responseMd,
      sourceLinks: sourceLinks,
      source: 'ai model',
    );
  }

  Future<HeritageSite?> _anySite(Session session) async {
    final all = await HeritageSite.db.find(session);
    if (all.isEmpty) return null;
    return all[Random().nextInt(all.length)];
  }

  static Future<bool> _verifyUrl(String url) async {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null || !uri.hasScheme) return false;
      final res = await http
          .get(uri, headers: {'User-Agent': 'Mozilla/5.0'})
          .timeout(const Duration(seconds: 15));
      return res.statusCode >= 200 && res.statusCode < 400;
    } catch (_) {
      return false;
    }
  }
}

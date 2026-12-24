import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';

/// Gnani (Evon LLM + Timbre TTS) client — Dart port of Python `gnani.py`.
class GnaniException implements Exception {
  final int status;
  final String body;
  GnaniException(this.status, this.body);
  @override
  String toString() =>
      'Gnani HTTP $status: ${body.substring(0, body.length > 200 ? 200 : body.length)}';
}

abstract final class GnaniService {
  static const _llmUrl = 'https://api.vachana.ai/v1/chat/completions';
  static const _ttsUrl = 'https://api.vachana.ai/api/v1/tts/inference';

  static const langCodes = {'en': 'en-IN', 'hi': 'hi-IN', 'mr': 'mr-IN'};
  static const langNames = {
    'en': 'English',
    'hi': 'Hindi',
    'mr': 'Marathi',
  };

  static const emotionTags = [
    '<excited>',
    '<whispers>',
    '<laugh>',
    '<giggle>',
    '<pauses>',
    '<sigh>',
    '<slow>',
    '<shouting>',
    '<sniffles>',
    '<yawns>',
  ];

  static Map<String, String> get _headers => {
    'X-API-Key-ID': AppConfig.gnaniApiKey,
    'Content-Type': 'application/json',
  };

  static bool get configured => AppConfig.gnaniApiKey.isNotEmpty;

  /// One chat-completion call. Returns the assistant message map.
  static Future<Map<String, dynamic>> chat(
    List<Map<String, dynamic>> messages, {
    int maxTokens = 1200,
    List<Map<String, dynamic>>? tools,
    Object? toolChoice,
    bool jsonMode = false,
  }) async {
    if (!configured) throw GnaniException(0, 'GNANI_API_KEY missing');
    final body = <String, dynamic>{
      'model': AppConfig.gnaniLlmModel,
      'messages': messages,
      'temperature': 0.7,
      'max_tokens': maxTokens,
      'reasoning_effort': 'none',
    };
    if (tools != null) body['tools'] = tools;
    if (toolChoice != null) body['tool_choice'] = toolChoice;
    if (jsonMode) body['response_format'] = {'type': 'json_object'};

    final http.Response res;
    try {
      res = await http
          .post(Uri.parse(_llmUrl), headers: _headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 120));
    } catch (e) {
      throw GnaniException(0, '$e');
    }
    if (res.statusCode != 200) throw GnaniException(res.statusCode, res.body);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['choices'] as List).first['message'] as Map<String, dynamic>;
  }

  /// Function-tool loop with our server-side tools (no Gnani web_search
  /// quota). Gnani rejects `tool_choice="required"` with >1 tool and with
  /// the built-in web_search (verified live in Python), so tools are forced
  /// one-by-one by name first, then the model decides.
  static Future<({Map<String, dynamic> message, List<String> urls})>
  chatWithServerTools(
    List<Map<String, dynamic>> messages,
    Future<String> Function(String name, String arguments) executeTool,
    List<Map<String, dynamic>> toolDefs, {
    int maxTokens = 1500,
    int maxRounds = 4,
  }) async {
    final convo = List<Map<String, dynamic>>.from(messages);
    final collected = <String>[];
    Map<String, dynamic> message = {};
    final forceOrder = <String>[
      for (final d in toolDefs)
        if ((d['function'] as Map?)?['name'] is String)
          (d['function'] as Map)['name'] as String,
    ];

    for (var rnd = 0; rnd <= maxRounds; rnd++) {
      final Object tc = rnd < forceOrder.length
          ? {
              'type': 'function',
              'function': {'name': forceOrder[rnd]},
            }
          : 'auto';
      message = await chat(
        convo,
        maxTokens: maxTokens,
        tools: toolDefs,
        toolChoice: tc,
      );
      final calls = <Map<String, dynamic>>[
        for (final c in (message['tool_calls'] as List? ?? []))
          if (c is Map && c['function'] != null) Map<String, dynamic>.from(c),
      ];
      if (calls.isEmpty) break;
      convo.add({
        'role': 'assistant',
        'content': message['content'],
        'tool_calls': [
          for (final c in calls)
            {
              'id': c['id'],
              'type': 'function',
              'function': {
                'name': (c['function'] as Map)['name'] ?? '',
                'arguments': (c['function'] as Map)['arguments'] ?? '{}',
              },
            },
        ],
      });
      for (final call in calls) {
        final fn = call['function'] as Map;
        final result = await executeTool(
          fn['name'] as String? ?? '',
          fn['arguments']?.toString() ?? '{}',
        );
        try {
          _collectUrls(jsonDecode(result), collected);
        } catch (_) {}
        convo.add({
          'role': 'tool',
          'tool_call_id': call['id'],
          'content': result,
        });
      }
      if (rnd == maxRounds) {
        message = await chat(
          convo,
          maxTokens: maxTokens,
          tools: toolDefs,
          toolChoice: 'none',
        );
      }
    }
    // Dedupe, keep order.
    final seen = <String>{};
    final uniq = <String>[];
    for (final u in collected) {
      if (seen.add(u)) uniq.add(u);
    }
    return (message: message, urls: uniq);
  }

  static void _collectUrls(Object? obj, List<String> out) {
    if (obj is Map) {
      obj.forEach((k, v) {
        if ((k == 'url' || k == 'link' || k == 'href') &&
            v is String &&
            v.startsWith('http')) {
          out.add(v);
        } else {
          _collectUrls(v, out);
        }
      });
    } else if (obj is List) {
      for (final v in obj) {
        _collectUrls(v, out);
      }
    }
  }

  /// Parse a possibly fenced JSON object out of LLM text.
  static Map<String, dynamic> parseJsonContent(String content) {
    var text = content.trim();
    text = text.replaceAll(RegExp(r'^```(?:json)?\s*|\s*```$'), '');
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start != -1 && end > start) {
        return jsonDecode(text.substring(start, end + 1))
            as Map<String, dynamic>;
      }
      rethrow;
    }
  }

  /// Story text with Gnani emotion tags (guaranteed >= 4 tags).
  static Future<String> storyForSite(
    String siteName,
    String category,
    String lang,
  ) async {
    final langName = langNames[lang] ?? 'English';
    final system =
        'You are a warm storyteller narrating heritage stories '
        'aloud. Write in $langName. Output ONLY the story text, no title, '
        'no markdown. Duration: about 180-240 words, suitable to read aloud. '
        'Insert Gnani audio/emotion tags inline at natural moments, using '
        'ONLY these tags: ${emotionTags.join(', ')}. '
        'MANDATORY: include at least 5 of these tags spread across the story, '
        'placed right before the sentences they colour. Tags are standalone '
        'inline markers (for example: \'<pauses> Look at these 500-year-old '
        'walls. <excited> Can you feel it?\'); never use closing tags like '
        '</excited>. Never explain the tags.';
    final user =
        'Tell a moving guided-tour story about $siteName in '
        'Maharashtra (category: $category). Make listeners feel the place: '
        'what it is, who built it, one dramatic moment from its past, and '
        'why it matters today.';

    final message = await chat([
      {'role': 'system', 'content': system},
      {'role': 'user', 'content': user},
    ], maxTokens: 1200);
    var text = (message['content'] as String? ?? '').trim();

    final tagRe = RegExp(
      r'<(excited|whispers|laugh|giggle|pauses|sigh|slow|shouting|sniffles|yawns)>',
    );
    if (tagRe.allMatches(text).length < 4) {
      final sentences = text
          .replaceAll('\n', ' ')
          .split(RegExp(r'(?<=[.!?])\s+'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      const sprinkle = [
        '<excited>',
        '<pauses>',
        '<whispers>',
        '<sigh>',
        '<slow>',
        '<pauses>',
      ];
      final out = <String>[];
      var ti = 0;
      for (var i = 0; i < sentences.length; i++) {
        final sent = sentences[i];
        if (i % 2 == 0 && ti < sprinkle.length && !sent.startsWith(tagRe)) {
          out.add('${sprinkle[ti]} $sent');
          ti++;
        } else {
          out.add(sent);
        }
      }
      text = out.join(' ');
    }
    // Gnani TTS REST limit is 2048 chars — stay safely under, cut at a
    // sentence end.
    if (text.length > 1900) {
      var cut = text.substring(0, 1900);
      final dot = cut.lastIndexOf(RegExp(r'[.!?] '));
      if (dot > 800) cut = cut.substring(0, dot + 1);
      text = cut;
    }
    return text;
  }

  /// Gnani Timbre TTS -> MP3 bytes.
  static Future<List<int>> ttsSynthesize(
    String text, {
    String? voice,
    String lang = 'en',
  }) async {
    if (!configured) throw GnaniException(0, 'GNANI_API_KEY missing');
    final body = {
      'text': text,
      'voice': voice ?? AppConfig.gnaniTtsVoice,
      'model': AppConfig.gnaniTtsModel,
      'language': langCodes[lang] ?? 'en-IN',
      'audio_config': {
        'sample_rate': 24000,
        'container': 'mp3',
        'bitrate': '128k',
      },
    };
    final http.Response res;
    try {
      res = await http
          .post(Uri.parse(_ttsUrl), headers: _headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 180));
    } catch (e) {
      throw GnaniException(0, '$e');
    }
    if (res.statusCode != 200) {
      throw GnaniException(res.statusCode, res.body);
    }
    return res.bodyBytes;
  }
}

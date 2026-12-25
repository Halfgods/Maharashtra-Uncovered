import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

import '../generated/protocol.dart';
import 'app_config.dart';
import 'gnani_service.dart';

/// Fully automatic contribution verification — Dart port of Python
/// `verify.py` (no human check, no local ML models):
/// 1. Blur + resolution (Laplacian variance on downscaled grayscale)
/// 2. Place match (EXIF GPS when present, else Gemini vision)
/// 3. Image vulgarity (Gemini) + text relevance/abuse (Gnani + wordlist)
abstract final class VerifyService {
  static const blurMin = 100.0;
  static const minDimension = 512;
  static const gpsPassKm = 5.0;
  static const gpsFailKm = 25.0;

  // Deterministic abusive-word gate (LLM alone missed abuse in testing).
  static const abusiveWords = {
    'chutiya',
    'chutiye',
    'chutia',
    'madarchod',
    'bhenchod',
    'behenchod',
    'bhosdike',
    'bhosdika',
    'harami',
    'kamine',
    'kamina',
    'ullu',
    'bewakoof',
    'bakwaas',
    'gand',
    'gandu',
    'lund',
    'chod',
    'chut',
    'fuck',
    'fucker',
    'fucking',
    'bitch',
    'bastard',
    'asshole',
    'motherfucker',
    'sala',
    'saala',
    'raand',
    'randi',
    'hijra',
  };

  static img.Image? decode(Uint8List bytes) {
    try {
      return img.decodeImage(bytes);
    } catch (_) {
      return null;
    }
  }

  /// Blur score + dimensions. Throws FormatException if undecodable.
  static Map<String, dynamic> blurAndSize(Uint8List bytes) {
    final decoded = decode(bytes);
    if (decoded == null) throw const FormatException('could not decode image');
    final w = decoded.width;
    final h = decoded.height;

    var gray = decoded;
    // Laplacian variance is resolution-dependent: normalise size first
    // (same trick as the Python/OpenCV version).
    final maxSide = math.max(w, h);
    if (maxSide > 1000) {
      final scale = 1000 / maxSide;
      gray = img.copyResize(
        decoded,
        width: (w * scale).round(),
        height: (h * scale).round(),
      );
    }
    final gw = gray.width;
    final gh = gray.height;
    // Grayscale luminance matrix.
    final lum = Float64List(gw * gh);
    for (var y = 0; y < gh; y++) {
      for (var x = 0; x < gw; x++) {
        final p = gray.getPixel(x, y);
        lum[y * gw + x] = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
      }
    }
    // Laplacian (4-neighbour) mean/variance over the interior.
    var sum = 0.0;
    var sumSq = 0.0;
    var n = 0;
    for (var y = 1; y < gh - 1; y++) {
      for (var x = 1; x < gw - 1; x++) {
        final i = y * gw + x;
        final lap =
            4 * lum[i] - lum[i - 1] - lum[i + 1] - lum[i - gw] - lum[i + gw];
        sum += lap;
        sumSq += lap * lap;
        n++;
      }
    }
    final mean = n == 0 ? 0.0 : sum / n;
    final variance = n == 0 ? 0.0 : (sumSq / n) - mean * mean;
    final score = variance < 0 ? 0.0 : variance;
    return {
      'blur_score': (score * 10).round() / 10,
      'is_blurry': score < blurMin,
      'width': w,
      'height': h,
      'resolution_ok': math.min(w, h) >= minDimension,
    };
  }

  static double _toDegrees(img.IfdValue values, String ref) {
    double d(int i) => values.toDouble(i);
    var v = d(0) + d(1) / 60 + d(2) / 3600;
    if (ref == 'S' || ref == 'W') v = -v;
    return v;
  }

  /// EXIF GPS coordinates if the image carries them, else null.
  static Map<String, double>? exifGps(Uint8List bytes) {
    try {
      final decoded = decode(bytes);
      if (decoded == null || !decoded.hasExif) return null;
      final gps = decoded.exif.gpsIfd;
      final latVals = gps.data[0x2];
      final lonVals = gps.data[0x4];
      if (latVals == null || lonVals == null) return null;
      final latRef = '${gps.data[0x1] ?? ''}';
      final lonRef = '${gps.data[0x3] ?? ''}';
      return {
        'lat': _toDegrees(latVals, latRef),
        'lon': _toDegrees(lonVals, lonRef),
      };
    } catch (_) {
      return null;
    }
  }

  static double haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371.0;
    final dp = (lat2 - lat1) * math.pi / 180;
    final dl = (lon2 - lon1) * math.pi / 180;
    final a =
        math.sin(dp / 2) * math.sin(dp / 2) +
        math.cos(lat1 * math.pi / 180) *
            math.cos(lat2 * math.pi / 180) *
            math.sin(dl / 2) *
            math.sin(dl / 2);
    return 2 * r * math.asin(math.sqrt(a));
  }

  static String _mimeOf(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (bytes.length >= 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }
    if (bytes.length >= 4 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46) {
      return 'image/webp';
    }
    return 'image/jpeg';
  }

  /// Gemini vision: is this the claimed place? Is it vulgar?
  static Future<Map<String, dynamic>> visionPlaceCheck(
    Uint8List bytes,
    String claimedName,
  ) async {
    final key = AppConfig.geminiApiKey;
    if (key.isEmpty) {
      return {
        'source': 'vision',
        'is_same_place': false,
        'error': 'vision not configured: GEMINI_API_KEY missing',
      };
    }
    final prompt =
        "Look at this photo. Is it a photo of '$claimedName' in "
        'Maharashtra, India? Answer ONLY JSON: {"is_same_place": true/false, '
        '"place_guess": "name of place in photo", "is_vulgar": true/false, '
        '"reason": "one short sentence"}. Be strict: a similar-looking '
        'fort, cave or temple is NOT the same place. is_vulgar must be true '
        'if the image contains nudity, sexual or obscene/vulgar content.';
    final payload = {
      'contents': [
        {
          'parts': [
            {'text': prompt},
            {
              'inline_data': {
                'mime_type': _mimeOf(bytes),
                'data': base64Encode(bytes),
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0,
        'responseMimeType': 'application/json',
      },
    };
    final models = <String>{
      AppConfig.geminiVisionModel,
      'gemini-3.5-flash-lite',
      'gemini-flash-latest',
    };
    var lastErr = '';
    for (final model in models) {
      final http.Response res;
      try {
        res = await http
            .post(
              Uri.parse(
                'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
              ).replace(queryParameters: {'key': key}),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            )
            .timeout(const Duration(seconds: 90));
      } catch (e) {
        return {
          'source': 'vision',
          'is_same_place': false,
          'error': '$e'.substring(0, math.min(200, '$e'.length)),
        };
      }
      if (res.statusCode == 404 || res.statusCode == 503) {
        lastErr = '$model HTTP ${res.statusCode}';
        continue;
      }
      if (res.statusCode != 200) {
        return {
          'source': 'vision',
          'is_same_place': false,
          'error': 'vision HTTP ${res.statusCode}: ${res.body}',
        };
      }
      try {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final cand =
            (data['candidates'] as List).first['content']['parts'].first['text']
                as String;
        final parsed = jsonDecode(cand) as Map<String, dynamic>;
        return {
          'source': 'vision',
          'is_same_place': parsed['is_same_place'] == true,
          'is_vulgar': parsed['is_vulgar'] == true,
          'place_guess': '${parsed['place_guess'] ?? ''}'.substring(
            0,
            math.min(120, '${parsed['place_guess'] ?? ''}'.length),
          ),
          'reason': '${parsed['reason'] ?? ''}'.substring(
            0,
            math.min(200, '${parsed['reason'] ?? ''}'.length),
          ),
        };
      } catch (e) {
        return {
          'source': 'vision',
          'is_same_place': false,
          'error': 'unparsable vision reply: $e',
        };
      }
    }
    return {
      'source': 'vision',
      'is_same_place': false,
      'error': lastErr.isEmpty ? 'no model worked' : lastErr,
    };
  }

  static Map<String, dynamic> localAbuseScan(String text) {
    final tokens = RegExp(
      r'[^\W\d_]+',
      unicode: true,
    ).allMatches(text.toLowerCase()).map((m) => m.group(0)!).toSet();
    final found = tokens.intersection(abusiveWords).toList()..sort();
    return {'has_abuse': found.isNotEmpty, 'found_words': found};
  }

  static Future<Map<String, dynamic>> textRelevance(
    HeritageSite site,
    String userText,
  ) async {
    const system =
        'You judge a short visitor-contribution text (the '
        'visitor\'s personal experience of a heritage site: memories, '
        'feelings, tips, observations). It does NOT need facts. Answer ONLY '
        'JSON: {"relevant": true/false, "has_abuse": true/false, '
        '"reason": "..."}. relevant=false ONLY if: spam/ads, unrelated '
        'topic, or clearly about a different place. has_abuse=true if the '
        'text contains abusive/profane/vulgar/hateful words or insults (in '
        'any language, including Hinglish/Hindi abuses). Mild informal '
        'language is fine.';
    final user =
        'Heritage site: ${site.name} (category: ${site.category}, '
        'Maharashtra, India).\nUser text: '
        '"${userText.length > 1500 ? userText.substring(0, 1500) : userText}"';
    final msg = await GnaniService.chat(
      [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ],
      maxTokens: 300,
      jsonMode: true,
    );
    final data = GnaniService.parseJsonContent(
      (msg['content'] as String? ?? '').trim(),
    );
    return {
      'relevant': data['relevant'] == true,
      'has_abuse': data['has_abuse'] == true,
      'reason': '${data['reason'] ?? ''}'.substring(
        0,
        math.min(200, '${data['reason'] ?? ''}'.length),
      ),
    };
  }

  /// Full pipeline. [imageBytes] must be a still image (caller extracts a
  /// frame for videos). Returns checks map with passed/failed keys.
  static Future<Map<String, dynamic>> verifyContribution(
    HeritageSite site,
    Uint8List imageBytes,
    String userText,
  ) async {
    final checks = <String, dynamic>{};
    final failed = <String>[];

    final q = blurAndSize(imageBytes);
    checks.addAll(q);
    if (q['is_blurry'] == true) failed.add('blurry');
    if (q['resolution_ok'] != true) failed.add('low_resolution');

    final lines = userText.split('\n').where((l) => l.trim().isNotEmpty).length;
    final sentences = userText
        .split(RegExp(r'[.!?।]+'))
        .where((s) => s.trim().isNotEmpty)
        .length;
    checks['experience'] = {
      'lines': lines,
      'sentences': sentences,
      'units': lines > 1 ? lines : sentences,
    };

    final gps = exifGps(imageBytes);
    var exifPass = false;
    var gpsFar = false;
    if (gps != null) {
      final dist = haversineKm(gps['lat']!, gps['lon']!, site.lat, site.lon);
      checks['exif_gps'] = {
        'lat': gps['lat'],
        'lon': gps['lon'],
        'distance_km': (dist * 100).round() / 100,
      };
      exifPass = dist <= gpsPassKm;
      gpsFar = dist > gpsFailKm;
    }
    final vision = await visionPlaceCheck(imageBytes, site.name);
    var placeOk = exifPass || vision['is_same_place'] == true;
    if (gpsFar) placeOk = false;
    checks['place'] = {
      'is_same_place': placeOk,
      'exif_pass': exifPass,
      'vision': vision,
    };
    if (!placeOk) failed.add('place_mismatch');
    checks['is_vulgar'] = vision['is_vulgar'];
    if (vision['is_vulgar'] == true) failed.add('vulgar_image');

    Map<String, dynamic> rel;
    try {
      rel = await textRelevance(site, userText);
    } catch (e) {
      rel = {
        'relevant': false,
        'has_abuse': false,
        'reason': 'check failed: $e'.substring(
          0,
          math.min(200, 'check failed: $e'.length),
        ),
      };
    }
    checks['text'] = rel;
    if (rel['relevant'] != true) failed.add('text_irrelevant');
    final abuseLocal = localAbuseScan(userText);
    checks['abuse_scan'] = abuseLocal;
    if (abuseLocal['has_abuse'] == true || rel['has_abuse'] == true) {
      failed.add('abusive_text');
    }

    checks['passed'] = failed.isEmpty;
    checks['failed'] = failed;
    return checks;
  }
}

import 'dart:io';

/// Runtime configuration for external services (Gnani, Gemini).
/// Media files live on Serverpod Storage, so no storage credentials exist.
///
/// Values come from environment variables first (Serverpod Cloud secrets /
/// variables, or a local shell export). If a variable is *absent*, the
/// FastAPI project's `main/.env` is parsed as a local-dev fallback so the
/// same keys work without re-exporting them. Setting a variable to an empty
/// string disables the fallback for that key (used by tests to run offline).
abstract final class AppConfig {
  static Map<String, String>? _envFileCache;

  static String value(String key, {String fallback = ''}) {
    final env = Platform.environment;
    if (env.containsKey(key)) return env[key] ?? fallback;
    return _envFile()[key] ?? fallback;
  }

  static Map<String, String> _envFile() {
    if (_envFileCache != null) return _envFileCache!;
    final parsed = <String, String>{};
    for (final file in _candidateEnvFiles()) {
      try {
        if (!file.existsSync()) continue;
        for (final line in file.readAsLinesSync()) {
          final trimmed = line.trim();
          if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
          final eq = trimmed.indexOf('=');
          if (eq <= 0) continue;
          var v = trimmed.substring(eq + 1).trim();
          if (v.length >= 2 &&
              ((v.startsWith('"') && v.endsWith('"')) ||
                  (v.startsWith("'") && v.endsWith("'")))) {
            v = v.substring(1, v.length - 1);
          }
          parsed[trimmed.substring(0, eq).trim()] = v;
        }
        break;
      } catch (_) {
        // Keep searching other candidates.
      }
    }
    _envFileCache = parsed;
    return parsed;
  }

  static List<File> _candidateEnvFiles() {
    final files = <File>[];
    final explicit = Platform.environment['HERITAGE_ENV_FILE'];
    if (explicit != null && explicit.isNotEmpty) files.add(File(explicit));
    // FastAPI project on this laptop (dev fallback only; cloud uses env).
    files.add(
      File('/home/bhavesh/Desktop/maharashtra_heritage_site/main/.env'),
    );
    // Walk up from cwd looking for main/.env (when run inside the repo).
    var dir = Directory.current;
    for (var i = 0; i < 5; i++) {
      files.add(File('${dir.path}/main/.env'));
      files.add(File('${dir.path}/.env'));
      if (dir.parent.path == dir.path) break;
      dir = dir.parent;
    }
    return files;
  }

  static String get gnaniApiKey => value('GNANI_API_KEY');
  static String get gnaniLlmModel =>
      value('GNANI_LLM_MODEL', fallback: 'evon-v3.5');
  static String get gnaniTtsModel =>
      value('GNANI_TTS_MODEL', fallback: 'timbre-v3.0');
  static String get gnaniTtsVoice =>
      value('GNANI_TTS_VOICE', fallback: 'Shivani');
  static String get geminiApiKey => value('GEMINI_API_KEY');
  static String get geminiVisionModel =>
      value('GEMINI_VISION_MODEL', fallback: 'gemini-3.5-flash-lite');
  static String get opencodeSidecarUrl =>
      value('OPENCODE_SIDECAR_URL', fallback: 'http://127.0.0.1:4097');

  /// Shared secret the local OpenCode generation worker must present to the
  /// worker-only endpoints (GLB upload, legacy migration). Fails closed:
  /// when HERITAGE_WORKER_SECRET is unset, worker calls are rejected.
  /// Set the same value on the server (Cloud secret), in the worker's
  /// environment, and in tests.
  static String get workerSecret => value('HERITAGE_WORKER_SECRET');

  static bool workerAuthorized(String? secret) {
    final expected = workerSecret;
    if (expected.isEmpty) return false;
    return secret != null && secret.isNotEmpty && secret == expected;
  }
}

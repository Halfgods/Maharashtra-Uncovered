import 'package:maharashtra_uncovered/core/api/api_client.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/data/heritage_sites_loader.dart';

/// In-memory, session-only store. Nothing is written to disk, so every cached
/// response and preference disappears when the app process closes.
class HeritageRepository {
  HeritageRepository({ApiClient? client})
    : _client = client ?? ApiClient.instance;

  static final HeritageRepository instance = HeritageRepository();

  final ApiClient _client;
  Future<List<Contribution>>? _contributions;
  Future<HealthStatus>? _health;
  final Map<String, Future<FactResult>> _facts = {};

  static const storyLanguages = <String, String>{
    'en': 'English',
    'hi': 'हिंदी',
    'mr': 'मराठी',
  };

  String storyLanguage = 'en';

  ApiClient get client => _client;

  Future<List<HeritagePlace>> sites({bool refresh = false}) =>
      loadHeritageSites(client: _client, refresh: refresh);

  Future<List<Contribution>> contributions({bool refresh = false}) {
    if (refresh) _contributions = null;
    final cached = _contributions;
    if (cached != null) return cached;
    final future = _client.fetchContributions();
    _contributions = future.then(
      (items) => items,
      onError: (Object error) {
        if (identical(_contributions, future)) _contributions = null;
        throw error;
      },
    );
    return _contributions!;
  }

  Future<HealthStatus> health({bool refresh = false}) {
    if (refresh) _health = null;
    final cached = _health;
    if (cached != null) return cached;
    final future = _client.health();
    _health = future.then(
      (status) => status,
      onError: (Object error) {
        if (identical(_health, future)) _health = null;
        throw error;
      },
    );
    return _health!;
  }

  Future<FactResult> fact(String query, {String? lang, bool refresh = false}) {
    final text = query.trim();
    final language = lang ?? storyLanguage;
    final key = '$language::$text';
    if (refresh) _facts.remove(key);
    final cached = _facts[key];
    if (cached != null) return cached;
    late final Future<FactResult> future;
    future = _client
        .fetchFact(query: text, lang: language)
        .then(
          (result) => result,
          onError: (Object error) {
            if (identical(_facts[key], future)) _facts.remove(key);
            throw error;
          },
        );
    _facts[key] = future;
    return future;
  }

  /// Fetches the narration MP3 URL for [place] from the backend
  /// (generating + caching it server-side on first request). Async because
  /// Serverpod resolves stories by site id instead of a signed-less URL.
  Future<String> storyUrl(
    HeritagePlace place, {
    String? lang,
    bool refresh = false,
  }) => _client.fetchStoryUrl(
    name: place.name,
    id: place.id,
    lang: lang ?? storyLanguage,
    refresh: refresh,
  );

  void invalidateContributions() {
    _contributions = null;
  }

  /// Called when the app detaches so no session data lingers.
  void clear() {
    clearSitesCache();
    _contributions = null;
    _health = null;
    _facts.clear();
    storyLanguage = 'en';
  }
}

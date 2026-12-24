import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:maharashtra_heritage_client/maharashtra_heritage_client.dart'
    as sp;
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/api/view_3d_client.dart';

/// Serverpod API base URL (must end with `/` after normalization).
/// Local dev on a physical phone: `adb reverse tcp:8080 tcp:8080`, then the
/// default `http://localhost:8080/` reaches the laptop backend.
/// Production build:
/// `--dart-define=API_BASE_URL=https://maharashtra-undiscover.api.serverpod.space/`
const defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8080/',
);

String _normalizeBaseUrl(String url) => url.endsWith('/') ? url : '$url/';

/// Serverpod handles places, stories, facts and contributions. Only the
/// interactive 3D viewer connects to the Python backend.
class ApiClient {
  ApiClient({
    String? baseUrl,
    String view3DBaseUrl = defaultView3DBaseUrl,
    sp.Client? serverpodClient,
    http.Client? httpClient,
  }) : baseUrl = _normalizeBaseUrl(baseUrl ?? defaultApiBaseUrl),
       _view3d = View3DClient(baseUrl: view3DBaseUrl, httpClient: httpClient),
       _sp =
           serverpodClient ??
           sp.Client(
             _normalizeBaseUrl(baseUrl ?? defaultApiBaseUrl),
             // Fact/story/verify calls legitimately take 10-60s; the
             // Serverpod default (20s) kills them.
             connectionTimeout: const Duration(minutes: 5),
             httpClientOverride: httpClient,
           );

  static final ApiClient instance = ApiClient();

  final String baseUrl;
  final sp.Client _sp;
  final View3DClient _view3d;

  /// Serverpod int id <-> app string id (Mongo ObjectId when available,
  /// else the int id as a string). Populated by [fetchSites] and by
  /// [_resolveSiteId] lookups.
  final Map<String, int> _idByString = {};
  final Map<int, String> _stringById = {};

  ApiException _wrap(Object error) =>
      error is ApiException ? error : ApiException(error.toString());

  void _rememberSite(sp.HeritageSite site) {
    final id = site.id;
    if (id == null) return;
    final stringId = site.mongoId ?? '$id';
    _idByString[stringId] = id;
    _idByString['$id'] = id;
    if (site.mongoId != null) _idByString[site.mongoId!] = id;
    _stringById[id] = stringId;
  }

  /// Resolves an app string id (int string or Mongo ObjectId) — optionally
  /// falling back to a place name — to the Serverpod int site id.
  Future<int> _resolveSiteId(String raw, {String? name}) async {
    final trimmed = raw.trim();
    if (trimmed.isEmpty && (name == null || name.isEmpty)) {
      throw ApiException('No heritage site selected');
    }
    final asInt = int.tryParse(trimmed);
    if (asInt != null) return asInt;
    final known = _idByString[trimmed];
    if (known != null) return known;
    try {
      if (trimmed.isNotEmpty) {
        final byMongo = await _sp.places.getByMongoId(trimmed);
        if (byMongo != null) {
          _rememberSite(byMongo);
          return byMongo.id!;
        }
      }
      if (name != null && name.isNotEmpty) {
        final byName = await _sp.places.getByName(name);
        if (byName != null) {
          _rememberSite(byName);
          return byName.id!;
        }
      }
    } catch (e) {
      throw _wrap(e);
    }
    throw ApiException('Unknown heritage site: $raw');
  }

  Future<HealthStatus> health() async {
    try {
      await _sp.places.count();
      return const HealthStatus(status: 'ok', mongo: true);
    } catch (e) {
      throw _wrap(e);
    }
  }

  Future<List<HeritageSiteDto>> fetchSites() async {
    try {
      final sites = await _sp.places.getAll();
      final result = <HeritageSiteDto>[];
      for (final site in sites) {
        _rememberSite(site);
        result.add(
          HeritageSiteDto(
            id: site.mongoId ?? '${site.id}',
            name: site.name,
            lat: site.lat,
            lon: site.lon,
            category: site.category,
            ytVideo: site.ytVideo ?? '',
            imageUrl: site.imageUrl,
            pastImg: site.pastImg,
            // Generated GLBs are resolved by FastAPI each time the viewer opens.
            model3d: site.sketchfabModel,
          ),
        );
      }
      return result;
    } catch (e) {
      throw _wrap(e);
    }
  }

  String _mongoId(String id) {
    final value = id.trim();
    if (View3DClient.isSiteId(value)) return value.toLowerCase();
    return _stringById[int.tryParse(value)] ?? value;
  }

  Future<Model3DResult> resolve3D(String siteId) =>
      _view3d.get(_mongoId(siteId));

  Stream<Model3DResult> watch3D(String siteId) =>
      _view3d.watch(_mongoId(siteId));

  Future<List<Contribution>> fetchContributions() async {
    try {
      final items = await _sp.contributions.listAll();
      return [for (final item in items) _mapContribution(item)];
    } catch (e) {
      throw _wrap(e);
    }
  }

  Contribution _mapContribution(sp.Contribution item) {
    return Contribution(
      id: '${item.id}',
      siteId: _stringById[item.siteId] ?? '${item.siteId}',
      siteName: item.siteName,
      type: item.type,
      mediaUrl: item.mediaUrl,
      text: item.text,
      contributorName: item.contributorName,
      status: item.status,
      createdAt: item.createdAt.toLocal(),
    );
  }

  Future<FactResult> fetchFact({
    required String query,
    String lang = 'en',
  }) async {
    try {
      final result = await _sp.fact.answer(query: query, lang: lang);
      return FactResult(
        response: result.response,
        sourceLinks: result.sourceLinks,
        source: result.source,
      );
    } catch (e) {
      throw _wrap(e);
    }
  }

  /// Fetches (generating if needed) the narration MP3 for a site and
  /// returns its public Serverpod Storage URL, ready for the audio player.
  /// Replaces the old synchronous `/stories` URL builder: Serverpod
  /// resolves the story by int site id and returns the cached audio URL.
  Future<String> fetchStoryUrl({
    String? id,
    String? name,
    String lang = 'en',
    bool refresh = false,
  }) async {
    try {
      final int siteId;
      if (id != null && id.isNotEmpty) {
        siteId = await _resolveSiteId(id, name: name);
      } else if (name != null && name.isNotEmpty) {
        siteId = await _resolveSiteId(name, name: name);
      } else {
        throw ApiException('fetchStoryUrl needs a site id or name');
      }
      final story = await _sp.stories.getStory(
        siteId,
        lang: lang,
        refresh: refresh,
      );
      final url = story.audioUrl;
      if (url == null || url.isEmpty) {
        throw ApiException('Story audio is unavailable for this site');
      }
      return url;
    } catch (e) {
      throw _wrap(e);
    }
  }

  Future<Contribution> submitContribution({
    required String contributorName,
    required String contributorEmail,
    required String text,
    required String fileName,
    required Uint8List fileBytes,
    String? siteId,
    String? siteName,
    void Function(int sent, int total)? onProgress,
  }) async {
    try {
      final resolvedSiteId = await _resolveSiteId(siteId ?? '', name: siteName);
      // Serverpod sends the file as one ByteData payload (no streaming
      // progress); report completion once the call is made.
      onProgress?.call(fileBytes.length, fileBytes.length);
      final result = await _sp.contributions.submit(
        siteId: resolvedSiteId,
        contributorName: contributorName,
        contributorEmail: contributorEmail,
        text: text,
        fileName: fileName,
        fileData: ByteData.sublistView(fileBytes),
      );
      if (!result.passed || result.contribution == null) {
        throw ApiException(
          result.detail ?? 'Contribution failed verification',
          payload: {
            'failed_checks': result.failedChecks,
            if (result.detail != null) 'detail': result.detail,
          },
        );
      }
      return _mapContribution(result.contribution!);
    } catch (e) {
      throw _wrap(e);
    }
  }
}

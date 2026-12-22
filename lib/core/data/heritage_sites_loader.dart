import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:maharashtra_uncovered/core/api/api_client.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';

const _categoryNames = {
  'forts': 'Fort',
  'fort': 'Fort',
  'temples': 'Temple',
  'temple': 'Temple',
  'culture': 'Culture',
  'heritage': 'Heritage',
};

const _bundledSitesPath = 'docs/heritage-site.json';

final Map<ApiClient, Future<List<HeritagePlace>>> _sitesCache = {};

/// Loads the heritage list from the API, merging rich local content where
/// available. Falls back to the bundled JSON list when the API is unreachable.
Future<List<HeritagePlace>> loadHeritageSites({
  ApiClient? client,
  bool refresh = false,
}) {
  final api = client ?? ApiClient.instance;
  if (refresh) _sitesCache.remove(api);
  final cached = _sitesCache[api];
  if (cached != null) return cached;
  final future = _loadSites(api);
  _sitesCache[api] = future;
  future.then<void>(
    (_) {},
    onError: (Object error) {
      if (identical(_sitesCache[api], future)) _sitesCache.remove(api);
    },
  );
  return future;
}

/// Clears the in-memory site cache (called when the app closes).
void clearSitesCache() => _sitesCache.clear();

Future<List<HeritagePlace>> _loadSites(ApiClient client) async {
  try {
    final remote = await client.fetchSites();
    if (remote.isNotEmpty) return _mergeRemoteSites(remote);
  } catch (_) {
    // Fall through to the bundled list so the app still works offline.
  }
  return _loadBundledSites();
}

List<HeritagePlace> _mergeRemoteSites(List<HeritageSiteDto> remote) {
  final used = <int>{};
  final merged = <HeritagePlace>[];
  for (final rich in mapPlaces) {
    final richKey = _nameKey(rich.name);
    var matchIndex = -1;
    for (var i = 0; i < remote.length; i++) {
      if (used.contains(i)) continue;
      if (_matches(richKey, _nameKey(remote[i].name))) {
        matchIndex = i;
        break;
      }
    }
    if (matchIndex == -1) {
      merged.add(rich);
      continue;
    }
    used.add(matchIndex);
    merged.add(_mergeRich(rich, remote[matchIndex]));
  }
  for (var i = 0; i < remote.length; i++) {
    if (used.contains(i)) continue;
    merged.add(_placeFromDto(remote[i]));
  }
  return merged;
}

HeritagePlace _mergeRich(HeritagePlace rich, HeritageSiteDto dto) {
  return HeritagePlace(
    id: dto.id,
    name: rich.name,
    subtitle: rich.subtitle,
    location: rich.location,
    category: rich.category,
    image: rich.image.isNotEmpty ? rich.image : (dto.imageUrl ?? ''),
    description: rich.description,
    distance: rich.distance,
    didYouKnow: rich.didYouKnow,
    archiveImage: (dto.pastImg?.isNotEmpty ?? false)
        ? dto.pastImg!
        : rich.archiveImage,
    thenNow: rich.thenNow,
    audioDuration: rich.audioDuration,
    timeline: rich.timeline,
    facts: rich.facts,
    model3dUrl: _embedModelUrl(dto.model3d).isNotEmpty
        ? _embedModelUrl(dto.model3d)
        : rich.model3dUrl,
    modelGlbUrl: (dto.glbModel?.isNotEmpty ?? false)
        ? dto.glbModel!
        : rich.modelGlbUrl,
    videoUrl: dto.ytVideo.isNotEmpty ? dto.ytVideo : rich.videoUrl,
    latitude: dto.lat,
    longitude: dto.lon,
  );
}

HeritagePlace _placeFromDto(HeritageSiteDto dto) {
  final rawCategory = dto.category.trim().toLowerCase();
  final category =
      _categoryNames[rawCategory] ??
      (rawCategory.isEmpty
          ? 'Heritage'
          : '${rawCategory[0].toUpperCase()}${rawCategory.substring(1)}');
  return HeritagePlace(
    id: dto.id,
    name: dto.name.trim(),
    subtitle: 'Maharashtra, India',
    location: 'Maharashtra',
    category: category,
    image: dto.imageUrl ?? '',
    description: '',
    archiveImage: dto.pastImg ?? '',
    model3dUrl: _embedModelUrl(dto.model3d),
    modelGlbUrl: dto.glbModel ?? '',
    videoUrl: dto.ytVideo,
    latitude: dto.lat,
    longitude: dto.lon,
  );
}

String _embedModelUrl(String? url) {
  final value = url?.trim() ?? '';
  if (value.isEmpty) return '';
  if (value.contains('/embed')) return value;
  final match = RegExp(r'([0-9a-fA-F]{32})').firstMatch(value);
  if (match != null) {
    return 'https://sketchfab.com/models/${match.group(1)}/embed'
        '?autospin=0.2&autostart=1&preload=1&ui_theme=dark';
  }
  return value;
}

String _nameKey(String value) => value.toLowerCase().split(',').first.trim();

bool _matches(String richKey, String remoteKey) =>
    remoteKey == richKey ||
    remoteKey.startsWith(richKey) ||
    richKey.startsWith(remoteKey);

Future<List<HeritagePlace>> _loadBundledSites() async {
  final raw = await rootBundle.loadString(_bundledSitesPath);
  final items = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  final richPlaces = {
    for (final place in mapPlaces) _nameKey(place.name): place,
  };
  final sites = <HeritagePlace>[...mapPlaces];
  for (final (index, item) in items.indexed) {
    final name = (item['name_of_heritage_site'] as String? ?? '').trim();
    if (name.isEmpty) continue;
    final key = _nameKey(name);
    final duplicateOfRich = richPlaces.keys.any(
      (richName) => _matches(richName, key),
    );
    if (duplicateOfRich) continue;
    sites.add(_placeFromBundledJson(item, index));
  }
  return sites;
}

HeritagePlace _placeFromBundledJson(Map<String, dynamic> item, int index) {
  final name = (item['name_of_heritage_site'] as String).trim();
  final rawCategory = (item['category'] as String? ?? '').trim().toLowerCase();
  final category =
      _categoryNames[rawCategory] ??
      (rawCategory.isEmpty
          ? 'Heritage'
          : '${rawCategory[0].toUpperCase()}${rawCategory.substring(1)}');
  final imageUrl = item['image_url'] as String?;
  return HeritagePlace(
    id: 'site-${_slug(name)}-$index',
    name: name,
    subtitle: 'Maharashtra, India',
    location: 'Maharashtra',
    category: category,
    image: imageUrl ?? '',
    description: '',
    latitude: (item['lat'] as num).toDouble(),
    longitude: (item['lon'] as num).toDouble(),
  );
}

String _slug(String value) {
  final slug = value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return slug.isEmpty ? 'place' : slug;
}

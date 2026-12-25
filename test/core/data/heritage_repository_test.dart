import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maharashtra_heritage_client/maharashtra_heritage_client.dart'
    as sp;
import 'package:maharashtra_uncovered/core/api/api_client.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/data/heritage_repository.dart';

Object? _arg(http.Request request, String key) {
  final decoded = jsonDecode(request.body);
  if (decoded is Map<String, dynamic>) {
    if (decoded.containsKey(key)) return decoded[key];
    final data = decoded['data'];
    if (data is Map<String, dynamic>) return data[key];
  }
  return null;
}

void main() {
  late Map<String, int> hits;

  ApiClient buildApi() {
    hits = {'sites': 0, 'contributions': 0, 'health': 0, 'fact': 0};
    return ApiClient(
      baseUrl: 'https://api.test',
      httpClient: MockClient((request) async {
        if (request.url.path == '/places/getAll') {
          hits['sites'] = hits['sites']! + 1;
          return http.Response(
            jsonEncode([
              sp.HeritageSite(
                id: 5,
                mongoId: 'api-gateway',
                name: 'Gateway of India',
                lat: 18.92,
                lon: 72.83,
                category: 'heritage',
                imageUrl: 'https://img/gateway.jpg',
                ytVideo: 'https://youtu.be/abc',
                pastImg: 'https://img/gateway-old.jpg',
                sketchfabModel:
                    'https://sketchfab.com/3d-models/gateway-0123456789abcdef0123456789abcdef',
              ).toJson(),
            ]),
            200,
          );
        }
        if (request.url.path == '/contributions/listAll') {
          hits['contributions'] = hits['contributions']! + 1;
          return http.Response(jsonEncode([]), 200);
        }
        if (request.url.path == '/fact/answer') {
          hits['fact'] = hits['fact']! + 1;
          return http.Response(
            jsonEncode(
              sp.FactResult(
                response:
                    'Fact about ${_arg(request, 'query')} in ${_arg(request, 'lang')}',
                sourceLinks: const ['https://example.com/source'],
                source: 'ai model',
              ).toJson(),
            ),
            200,
          );
        }
        if (request.url.path == '/places/count') {
          hits['health'] = hits['health']! + 1;
          return http.Response('3', 200);
        }
        if (request.url.path == '/stories/getStory') {
          return http.Response(
            jsonEncode(
              sp.StoryResult(
                siteId: 7,
                siteName: 'Ajanta Caves',
                lang: '${_arg(request, 'lang')}',
                audioUrl: 'https://storage.example/story.mp3',
              ).toJson(),
            ),
            200,
          );
        }
        return http.Response('not found', 404);
      }),
    );
  }

  test('caches heritage sites in memory and refetches after clear', () async {
    final repo = HeritageRepository(client: buildApi());
    final first = await repo.sites();
    final second = await repo.sites();

    expect(hits['sites'], 1);
    expect(identical(first, second), isTrue);
    final gateway = first.firstWhere((p) => p.name == 'Gateway of India');
    expect(gateway.id, 'api-gateway');
    expect(gateway.image, startsWith('assets/'));
    expect(gateway.videoUrl, 'https://youtu.be/abc');
    expect(gateway.archiveImage, 'https://img/gateway-old.jpg');
    expect(gateway.description, isNotEmpty);
    expect(
      gateway.model3dUrl,
      contains('/models/0123456789abcdef0123456789abcdef/embed'),
    );

    repo.clear();
    await repo.sites();
    expect(hits['sites'], 2);
  });

  test('caches contributions, supports refresh and invalidation', () async {
    final repo = HeritageRepository(client: buildApi());

    await repo.contributions();
    await repo.contributions();
    expect(hits['contributions'], 1);

    await repo.contributions(refresh: true);
    expect(hits['contributions'], 2);

    repo.invalidateContributions();
    await repo.contributions();
    expect(hits['contributions'], 3);

    repo.clear();
    await repo.contributions();
    expect(hits['contributions'], 4);
  });

  test(
    'caches health, supports refresh, and clears session language',
    () async {
      final repo = HeritageRepository(client: buildApi());
      repo.storyLanguage = 'mr';

      await repo.health();
      await repo.health();
      expect(hits['health'], 1);

      await repo.health(refresh: true);
      expect(hits['health'], 2);

      repo.clear();
      expect(repo.storyLanguage, 'en');
      await repo.health();
      expect(hits['health'], 3);
    },
  );

  test('story URL uses stored session language', () async {
    final repo = HeritageRepository(client: buildApi());
    const place = HeritagePlace(
      id: '7',
      name: 'Ajanta Caves',
      subtitle: '',
      location: '',
      category: 'Heritage',
      image: '',
      description: '',
    );

    repo.storyLanguage = 'hi';
    final url = await repo.storyUrl(place);
    expect(url, 'https://storage.example/story.mp3');
  });

  test('caches facts per language and clears them on close', () async {
    final repo = HeritageRepository(client: buildApi());

    final english = await repo.fact('Ajanta Caves', lang: 'en');
    final again = await repo.fact('Ajanta Caves', lang: 'en');
    expect(hits['fact'], 1);
    expect(identical(english, again), isTrue);
    expect(english.sourceLinks, ['https://example.com/source']);

    final marathi = await repo.fact('Ajanta Caves', lang: 'mr');
    expect(hits['fact'], 2);
    expect(marathi.response, contains('in mr'));

    await repo.fact('Ajanta Caves', lang: 'en', refresh: true);
    expect(hits['fact'], 3);

    repo.clear();
    await repo.fact('Ajanta Caves', lang: 'en');
    expect(hits['fact'], 4);
  });
}

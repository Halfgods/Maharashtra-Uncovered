import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maharashtra_uncovered/core/api/api_client.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';

ApiClient _client(MockClientHandler handler) =>
    ApiClient(httpClient: MockClient(handler), baseUrl: 'https://api.test');

void main() {
  test('parses health response', () async {
    final api = _client((request) async {
      expect(request.url.path, '/health');
      return http.Response(jsonEncode({'status': 'ok', 'mongo': true}), 200);
    });
    final health = await api.health();
    expect(health.isHealthy, isTrue);
  });

  test('parses heritage sites including nullable fields', () async {
    final api = _client((request) async {
      expect(request.url.path, '/');
      return http.Response(
        jsonEncode([
          {
            'name_of_heritage_site': 'Ajanta Caves',
            'lat': 20.55,
            'lon': 75.7,
            'category': 'heritage',
            'image_url': 'https://img/a.jpg',
            'yt_video': 'https://youtu.be/x',
            'past_img': null,
            '3d_model': 'https://sketchfab.com/3d-models/ajanta-abc',
            'id': 'abc123',
          },
        ]),
        200,
      );
    });
    final sites = await api.fetchSites();
    expect(sites, hasLength(1));
    expect(sites.first.id, 'abc123');
    expect(sites.first.name, 'Ajanta Caves');
    expect(sites.first.lat, 20.55);
    expect(sites.first.ytVideo, 'https://youtu.be/x');
    expect(sites.first.pastImg, isNull);
    expect(sites.first.model3d, contains('sketchfab'));
  });

  test('parses contributions and ignores internal/private fields', () async {
    final api = _client((request) async {
      expect(request.url.path, '/contributions');
      return http.Response(
        jsonEncode([
          {
            'site_id': 'site1',
            'site_name': 'Ajanta Caves',
            'type': 'image',
            'media_url': 'https://img/a.jpg',
            'text': 'Great visit',
            'contributor_name': 'Asha',
            'contributor_email': 'asha@example.com',
            'status': 'approved',
            'user_location': {'lat': 20.0, 'lon': 75.0},
            'checks': {'passed': true, 'failed': []},
            'created_at': '2026-12-21T22:41:06.863000',
            'id': 'c1',
          },
        ]),
        200,
      );
    });
    final items = await api.fetchContributions();
    expect(items, hasLength(1));
    expect(items.first.contributorName, 'Asha');
    expect(items.first.siteName, 'Ajanta Caves');
    expect(items.first.userLocation?.lat, 20.0);
    expect(items.first.isApproved, isTrue);
  });

  test('fetches and parses fact response', () async {
    late Uri captured;
    final api = _client((request) async {
      captured = request.url;
      expect(request.url.path, '/fact');
      return http.Response(
        jsonEncode({
          'response': 'Harishchandragad Fort is a hill fort.',
          'source_link': [
            'https://en.wikipedia.org/wiki/Harishchandragad',
            'https://giritvaa.com/story',
          ],
          'source': 'ai model',
        }),
        200,
      );
    });
    final fact = await api.fetchFact(
      query: 'Harishchandragad Fort',
      lang: 'mr',
    );
    expect(captured.queryParameters['query'], 'Harishchandragad Fort');
    expect(captured.queryParameters['lang'], 'mr');
    expect(fact.response, contains('hill fort'));
    expect(fact.sourceLinks, hasLength(2));
    expect(fact.source, 'ai model');
  });

  test('builds story audio URI with query params', () {
    final api = _client((_) async => http.Response('', 200));
    final uri = api.storyUri(
      name: 'Ajanta Caves',
      id: 'abc',
      lang: 'mr',
      voice: 'meera',
      refresh: true,
    );
    expect(uri.path, '/stories');
    expect(uri.queryParameters['name'], 'Ajanta Caves');
    expect(uri.queryParameters['id'], 'abc');
    expect(uri.queryParameters['lang'], 'mr');
    expect(uri.queryParameters['voice'], 'meera');
    expect(uri.queryParameters['refresh'], 'true');
  });

  test('submits multipart contribution and parses created item', () async {
    late http.Request captured;
    var lastSent = 0;
    var totalBytes = 0;
    final api = _client((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'id': 'new1',
          'site_id': 'site1',
          'site_name': 'Ajanta Caves',
          'type': 'image',
          'media_url': 'https://img/new.jpg',
          'text': 'My experience',
          'contributor_name': 'Asha',
          'status': 'approved',
          'created_at': '2026-12-22T10:00:00',
        }),
        201,
      );
    });
    final created = await api.submitContribution(
      contributorName: 'Asha',
      contributorEmail: 'asha@example.com',
      text: 'My experience',
      siteId: 'site1',
      siteName: 'Ajanta Caves',
      fileName: 'photo.jpg',
      fileBytes: Uint8List.fromList([1, 2, 3]),
      onProgress: (sent, total) {
        lastSent = sent;
        totalBytes = total;
      },
    );

    expect(created.id, 'new1');
    expect(totalBytes, greaterThan(0));
    expect(lastSent, totalBytes);
    expect(captured.method, 'POST');
    expect(captured.url.path, '/contributions');
    expect(captured.headers['content-type'], startsWith('multipart/form-data'));
    expect(captured.body, contains('Asha'));
    expect(captured.body, contains('asha@example.com'));
    expect(captured.body, contains('photo.jpg'));
  });

  test('throws ApiException with payload on 422 rejection', () async {
    final api = _client((request) async {
      return http.Response(
        jsonEncode({
          'detail': {
            'checks': {
              'failed': ['is_blurry'],
              'passed': false,
            },
          },
        }),
        422,
      );
    });
    try {
      await api.submitContribution(
        contributorName: 'Asha',
        contributorEmail: 'asha@example.com',
        text: 'My experience',
        fileName: 'photo.jpg',
        fileBytes: Uint8List.fromList([1]),
      );
      fail('Expected ApiException');
    } on ApiException catch (error) {
      expect(error.statusCode, 422);
      expect(error.payload, isA<Map>());
    }
  });
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maharashtra_heritage_client/maharashtra_heritage_client.dart'
    as sp;
import 'package:maharashtra_uncovered/core/api/api_client.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';

ApiClient _client(MockClientHandler handler) =>
    ApiClient(httpClient: MockClient(handler), baseUrl: 'https://api.test');

/// Reads one Serverpod endpoint argument from the JSON request body
/// (args are sent as a plain JSON object).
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
  test('health is ok when the Serverpod places endpoint answers', () async {
    final api = _client((request) async {
      expect(request.url.path, '/places/count');
      return http.Response('73', 200);
    });
    final health = await api.health();
    expect(health.isHealthy, isTrue);
  });

  test('parses heritage sites including nullable fields', () async {
    final api = _client((request) async {
      expect(request.url.path, '/places/getAll');
      return http.Response(
        jsonEncode([
          sp.HeritageSite(
            id: 42,
            mongoId: 'abc123',
            name: 'Ajanta Caves',
            lat: 20.55,
            lon: 75.7,
            category: 'heritage',
            imageUrl: 'https://img/a.jpg',
            ytVideo: 'https://youtu.be/x',
            pastImg: null,
            sketchfabModel: 'https://sketchfab.com/3d-models/ajanta-abc',
          ).toJson(),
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
      expect(request.url.path, '/contributions/listAll');
      return http.Response(
        jsonEncode([
          sp.Contribution(
            id: 9,
            siteId: 42,
            siteName: 'Ajanta Caves',
            type: 'image',
            mediaUrl: 'https://img/a.jpg',
            text: 'Great visit',
            contributorName: 'Asha',
            contributorEmail: '',
            status: 'approved',
            createdAt: DateTime.parse('2026-12-21T22:41:06.863000'),
          ).toJson(),
        ]),
        200,
      );
    });
    final items = await api.fetchContributions();
    expect(items, hasLength(1));
    expect(items.first.contributorName, 'Asha');
    expect(items.first.siteName, 'Ajanta Caves');
    expect(items.first.userLocation, isNull);
    expect(items.first.isApproved, isTrue);
  });

  test('fetches and parses fact response', () async {
    final api = _client((request) async {
      expect(request.url.path, '/fact/answer');
      expect(_arg(request, 'query'), 'Harishchandragad Fort');
      expect(_arg(request, 'lang'), 'mr');
      return http.Response(
        jsonEncode(
          sp.FactResult(
            response: 'Harishchandragad Fort is a hill fort.',
            sourceLinks: [
              'https://en.wikipedia.org/wiki/Harishchandragad',
              'https://giritvaa.com/story',
            ],
            source: 'ai model',
          ).toJson(),
        ),
        200,
      );
    });
    final fact = await api.fetchFact(
      query: 'Harishchandragad Fort',
      lang: 'mr',
    );
    expect(fact.response, contains('hill fort'));
    expect(fact.sourceLinks, hasLength(2));
    expect(fact.source, 'ai model');
  });

  test('fetchStoryUrl resolves the audio URL for a site', () async {
    final api = _client((request) async {
      expect(request.url.path, '/stories/getStory');
      expect(_arg(request, 'siteId'), 42);
      expect(_arg(request, 'lang'), 'mr');
      expect(_arg(request, 'refresh'), isTrue);
      return http.Response(
        jsonEncode(
          sp.StoryResult(
            siteId: 42,
            siteName: 'Ajanta Caves',
            lang: 'mr',
            audioUrl: 'https://storage.example/ajanta-mr.mp3',
          ).toJson(),
        ),
        200,
      );
    });
    final url = await api.fetchStoryUrl(
      id: '42',
      name: 'Ajanta Caves',
      lang: 'mr',
      refresh: true,
    );
    expect(url, 'https://storage.example/ajanta-mr.mp3');
  });

  test('submits contribution and parses created item', () async {
    late http.Request captured;
    var lastSent = 0;
    var totalBytes = 0;
    final api = _client((request) async {
      captured = request;
      return http.Response(
        jsonEncode(
          sp.ContributionResult(
            passed: true,
            contribution: sp.Contribution(
              id: 77,
              siteId: 1,
              siteName: 'Ajanta Caves',
              type: 'image',
              mediaUrl: 'https://storage.example/new.jpg',
              text: 'My experience',
              contributorName: 'Asha',
              contributorEmail: 'asha@example.com',
              status: 'approved',
              createdAt: DateTime.parse('2026-12-22T10:00:00'),
            ),
            failedChecks: const [],
          ).toJson(),
        ),
        200,
      );
    });
    final created = await api.submitContribution(
      contributorName: 'Asha',
      contributorEmail: 'asha@example.com',
      text: 'My experience',
      siteId: '1',
      siteName: 'Ajanta Caves',
      fileName: 'photo.jpg',
      fileBytes: Uint8List.fromList([1, 2, 3]),
      onProgress: (sent, total) {
        lastSent = sent;
        totalBytes = total;
      },
    );

    expect(created.id, '77');
    expect(totalBytes, 3);
    expect(lastSent, totalBytes);
    expect(captured.url.path, '/contributions/submit');
    expect(captured.body, contains('Asha'));
    expect(captured.body, contains('asha@example.com'));
    expect(captured.body, contains('photo.jpg'));
  });

  test('throws ApiException with failed checks on verification rejection', () async {
    final api = _client((request) async {
      return http.Response(
        jsonEncode(
          sp.ContributionResult(
            passed: false,
            failedChecks: const ['is_blurry'],
            detail: 'contribution failed AI verification and was removed',
          ).toJson(),
        ),
        200,
      );
    });
    try {
      await api.submitContribution(
        contributorName: 'Asha',
        contributorEmail: 'asha@example.com',
        text: 'My experience',
        siteId: '1',
        fileName: 'photo.jpg',
        fileBytes: Uint8List.fromList([1]),
      );
      fail('Expected ApiException');
    } on ApiException catch (error) {
      expect(error.message, contains('verification'));
      expect(error.payload, isA<Map>());
      expect(
        (error.payload as Map)['failed_checks'],
        contains('is_blurry'),
      );
    }
  });
}

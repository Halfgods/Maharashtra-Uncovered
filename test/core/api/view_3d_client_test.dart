import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maharashtra_heritage_client/maharashtra_heritage_client.dart'
    as sp;
import 'package:maharashtra_uncovered/core/api/api_client.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/api/view_3d_client.dart';

const id = '6b2979065bf5ce1bb4bb27c6';

void main() {
  test(
    'a real socket uses the FastAPI path, ignores pings and receives the GLB',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final base = 'http://127.0.0.1:${server.port}/python';
      server.listen((request) async {
        expect(request.uri.toString(), '/python/view-3d/ws?id=$id');
        final socket = await WebSocketTransformer.upgrade(request);
        socket.add('{"site_id":"$id","model_type":"generating"}');
        socket.add('{"event":"ping","model_type":"generating"}');
        socket.add(
          jsonEncode({
            'site_id': id,
            'model_type': 'glb',
            'url': 'https://res.cloudinary.com/demo/place.glb',
            'fallback_url': 'view-3d?id=$id&cached=true',
          }),
        );
        await socket.close();
      });
      final results = await ApiClient(view3DBaseUrl: base).watch3D(id).toList();
      expect(results.map((r) => r.type), ['generating', 'glb']);
      expect(results.last.url, 'https://res.cloudinary.com/demo/place.glb');
      expect(results.last.fallbackUrl, '$base/view-3d?id=$id&cached=true');
    },
  );

  test('places use Serverpod, but GET uses the original Mongo ID and no Serverpod GLB', () async {
    final api = ApiClient(
      baseUrl: 'https://cloud.example',
      view3DBaseUrl: 'https://python.example/heritage',
      httpClient: MockClient((request) async {
        if (request.url.host == 'cloud.example') {
          expect(request.url.path, '/places/getAll');
          return http.Response(
            jsonEncode([
              sp.HeritageSite(
                id: 33,
                mongoId: id,
                name: 'Lohagad Fort',
                lat: 18.7,
                lon: 73.4,
                category: 'forts',
                generated3dModel: 'https://storage.example/wrong.glb',
              ).toJson(),
            ]),
            200,
          );
        }
        expect(request.method, 'GET');
        expect(
          request.url.toString(),
          'https://python.example/heritage/view-3d?id=$id',
        );
        return http.Response(
          '{"model_type":"generating","retry_after":12}',
          202,
        );
      }),
    );
    expect((await api.fetchSites()).single.glbModel, isNull);
    final result = await api.resolve3D('33');
    expect(result.isGenerating, isTrue);
    expect(result.siteId, id);
    expect(result.retryAfter, 12);
  });

  View3DClient client(String body, [int status = 200]) => View3DClient(
    baseUrl: 'https://python.example/',
    httpClient: MockClient((_) async => http.Response(body, status)),
  );

  test('Sketchfab uses the embed, and local GLB links use FastAPI', () async {
    final sketchfab = await client(
      '{"model_type":"sketchfab","embed_url":"https://sketchfab.com/models/abc/embed"}',
    ).get(id);
    expect(
      sketchfab.embedUrl,
      startsWith('https://sketchfab.com/models/abc/embed?'),
    );
    final glb = await client(
      '{"model_type":"glb","url":"/contributions/files/a.glb"}',
    ).get(id);
    expect(glb.url, 'https://python.example/contributions/files/a.glb');
  });

  test('terminal worker errors hide raw details and stay terminal', () async {
    for (final type in ['failed', 'unavailable', 'error']) {
      final result = await client(
        '{"model_type":"$type","detail":"/private/worker"}',
        503,
      ).get(id);
      expect(result.type, type);
      expect(result.detail, isNot(contains('/private/worker')));
      expect(result.isGenerating, isFalse);
    }
  });

  test('bad IDs, missing sites and rate limits raise client errors', () async {
    await expectLater(
      client('{}').get('site-offline-1'),
      throwsA(isA<ApiException>()),
    );
    for (final code in [404, 422, 429, 500, 503]) {
      await expectLater(
        client('<html>', code).get(id),
        throwsA(isA<ApiException>()),
      );
    }
  });

  test(
    'malformed, mismatched and unsafe models never reach a WebView',
    () async {
      for (final body in [
        '<html>',
        '[]',
        '{}',
        '{"model_type":"glb","url":null}',
        '{"model_type":"glb","url":"not a URL"}',
        '{"model_type":"glb","url":"file:///private/secret"}',
        '{"model_type":"sketchfab","embed_url":"https://sketchfab.com.example/embed"}',
        '{"site_id":"another","model_type":"glb","url":"https://example.com/a.glb"}',
      ]) {
        await expectLater(client(body).get(id), throwsFormatException);
      }
    },
  );
}

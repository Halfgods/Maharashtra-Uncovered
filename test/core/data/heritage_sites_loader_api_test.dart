import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maharashtra_heritage_client/maharashtra_heritage_client.dart'
    as sp;
import 'package:maharashtra_uncovered/core/api/api_client.dart';
import 'package:maharashtra_uncovered/core/data/heritage_sites_loader.dart';

void main() {
  tearDown(clearSitesCache);

  test(
    'maps API-only sites with category, past image, video and 3D embed',
    () async {
      var calls = 0;
      final api = ApiClient(
        baseUrl: 'https://api.test',
        httpClient: MockClient((request) async {
          calls++;
          return http.Response(
            jsonEncode([
              sp.HeritageSite(
                id: 11,
                mongoId: 'ajanta-id',
                name: 'Ajanta Caves',
                lat: 20.5519,
                lon: 75.7033,
                category: 'heritage',
                imageUrl: 'https://img/ajanta.jpg',
                ytVideo: 'https://youtu.be/ajanta',
                pastImg: 'https://img/ajanta-old.jpg',
                sketchfabModel:
                    'https://sketchfab.com/3d-models/ajanta-abcdef0123456789abcdef0123456789',
              ).toJson(),
              sp.HeritageSite(
                id: 12,
                mongoId: 'moreshwar-id',
                name: 'Moreshwar Temple, Morgaon',
                lat: 18.276,
                lon: 74.317,
                category: 'temples',
                imageUrl: null,
                ytVideo: 'https://youtu.be/moreshwar',
                pastImg: null,
                sketchfabModel: null,
              ).toJson(),
            ]),
            200,
          );
        }),
      );

      final sites = await loadHeritageSites(client: api);
      expect(calls, 1);
      expect(sites, hasLength(7));

      final ajanta = sites.firstWhere((s) => s.id == 'ajanta-id');
      expect(ajanta.id, 'ajanta-id');
      expect(ajanta.category, 'Heritage');
      expect(ajanta.image, 'https://img/ajanta.jpg');
      expect(ajanta.archiveImage, 'https://img/ajanta-old.jpg');
      expect(ajanta.videoUrl, 'https://youtu.be/ajanta');
      expect(
        ajanta.model3dUrl,
        'https://sketchfab.com/models/abcdef0123456789abcdef0123456789/embed'
        '?autospin=0.2&autostart=1&preload=1&ui_theme=dark',
      );

      final moreshwar = sites.firstWhere((s) => s.id == 'moreshwar-id');
      expect(moreshwar.category, 'Temple');
      expect(moreshwar.image, isEmpty);
      expect(moreshwar.model3dUrl, isEmpty);
      expect(moreshwar.videoUrl, 'https://youtu.be/moreshwar');

      await loadHeritageSites(client: api);
      expect(calls, 1);

      await loadHeritageSites(client: api, refresh: true);
      expect(calls, 2);

      clearSitesCache();
    },
  );
}

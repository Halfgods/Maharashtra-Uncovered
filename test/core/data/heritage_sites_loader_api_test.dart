import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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
              {
                'id': 'ajanta-id',
                'name_of_heritage_site': 'Ajanta Caves',
                'lat': 20.5519,
                'lon': 75.7033,
                'category': 'heritage',
                'image_url': 'https://img/ajanta.jpg',
                'yt_video': 'https://youtu.be/ajanta',
                'past_img': 'https://img/ajanta-old.jpg',
                '3d_model': 'https://sketchfab.com/3d-models/ajanta-abcdef0123456789abcdef0123456789',
              },
              {
                'id': 'moreshwar-id',
                'name_of_heritage_site': 'Moreshwar Temple, Morgaon',
                'lat': 18.276,
                'lon': 74.317,
                'category': 'temples',
                'image_url': null,
                'yt_video': 'https://youtu.be/moreshwar',
                'past_img': null,
                '3d_model': null,
              },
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

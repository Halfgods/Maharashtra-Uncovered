import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:maharashtra_heritage_client/maharashtra_heritage_client.dart';

Future<void> main(List<String> args) async {
  final mode = args.isEmpty ? 'basic' : args.first;
  final apiUrl =
      Platform.environment['CHECK_API_URL'] ?? 'http://localhost:8080/';
  final client = Client(
    apiUrl.endsWith('/') ? apiUrl : '$apiUrl/',
    connectionTimeout: const Duration(minutes: 5),
  );
  print('api: $apiUrl');

  final seeded = await client.places.seedIfEmpty();
  print('seeded: $seeded');

  final synced = await client.places.syncSites();
  print('synced: $synced');

  final all = await client.places.getAll();
  print('places count: ${all.length}');
  if (all.isEmpty) exit(1);

  final ajanta = all.firstWhere((s) => s.name == 'Ajanta Caves');
  print('ajanta id=${ajanta.id} lat=${ajanta.lat} sketchfab=${ajanta.sketchfabModel != null}');

  final v = await client.view3d.get(ajanta.id!);
  print('view3d ajanta: ${v.modelType} embed=${v.embedUrl}');

  final sinhagad = all.firstWhere((s) => s.name == 'Sinhagad Fort');
  final sv = await client.view3d.get(sinhagad.id!);
  print('view3d sinhagad: ${sv.modelType} url=${sv.url}');

  final firstWatch =
      await client.view3d.watch(ajanta.id!).first.timeout(const Duration(seconds: 30));
  print('watch first: ${firstWatch.modelType}');

  if (mode == 'fact') {
    final fact = await client.fact.answer(
      query: 'Ajanta caves kisne aur kab banaya?',
      lang: 'en',
    );
    print('FACT source=${fact.source} links=${fact.sourceLinks}');
    print('FACT response[:400]: ${fact.response.substring(0, fact.response.length > 400 ? 400 : fact.response.length)}');
  }

  if (mode == 'migrate') {
    final secret = Platform.environment['HERITAGE_WORKER_SECRET'];
    final migrated = await client.view3d.migrateLegacyMedia(
      workerSecret: secret,
    );
    print('migrated legacy media rows: $migrated');
  }

  if (mode == 'story' || mode == 'story-fresh') {
    final story = await client.stories.getStory(
      ajanta.id!,
      lang: 'en',
      refresh: mode == 'story-fresh',
    );
    print('STORY audioUrl=${story.audioUrl} engine=${story.engine}');
    print('STORY text[:200]: ${story.text?.substring(0, (story.text?.length ?? 0) > 200 ? 200 : (story.text?.length ?? 0))}');
  }

  if (mode == 'contribute') {
    // Real-photo probe: download the site's own photo and submit it as a
    // contribution (exercises AI verification + Serverpod Storage).
    final imageUrl = ajanta.imageUrl!;
    final res = await http.get(Uri.parse(imageUrl));
    print('downloaded ${res.bodyBytes.length} bytes from $imageUrl');
    final result = await client.contributions.submit(
      siteId: ajanta.id!,
      contributorName: 'Test Visitor',
      contributorEmail: 'test@example.com',
      text: 'Visited the Ajanta Caves last month, the ancient paintings '
          'and rock-cut architecture were stunning.',
      fileName: 'ajanta.jpg',
      fileData: ByteData.sublistView(res.bodyBytes),
    );
    print(
      'CONTRIB passed=${result.passed} checks=${result.failedChecks} '
      'detail=${result.detail} mediaUrl=${result.contribution?.mediaUrl}',
    );
  }

  client.close();
  print('CHECK OK ($mode)');
  exit(0);
}

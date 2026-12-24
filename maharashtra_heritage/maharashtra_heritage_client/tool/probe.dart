import 'dart:io';

import 'package:maharashtra_heritage_client/maharashtra_heritage_client.dart';

/// Read-only probe: prints counts and one site's 3D resolution without
/// seeding/syncing (safe against production). Usage:
///   CHECK_API_URL=https://... dart run tool/probe.dart [Site Name]
Future<void> main(List<String> args) async {
  final apiUrl =
      Platform.environment['CHECK_API_URL'] ?? 'http://localhost:8080/';
  final client = Client(
    apiUrl.endsWith('/') ? apiUrl : '$apiUrl/',
    connectionTimeout: const Duration(minutes: 5),
  );
  try {
    final count = await client.places.count();
    print('places count: $count');
    final name = args.isEmpty ? 'Lohagad Fort' : args.join(' ');
    final site = await client.places.getByName(name);
    if (site == null) {
      print('site not found: $name');
      exit(1);
    }
    print('site: ${site.name} id=${site.id} mongo=${site.mongoId}');
    print('sketchfab: ${site.sketchfabModel}');
    print('generated glb: ${site.generated3dModel}');
    final v = await client.view3d.get(site.id!);
    print('view3d: ${v.modelType} url=${v.url} embed=${v.embedUrl}');
  } finally {
    client.close();
  }
}

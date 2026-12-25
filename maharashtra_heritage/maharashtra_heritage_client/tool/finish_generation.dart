import 'dart:io';
import 'dart:typed_data';

import 'package:maharashtra_heritage_client/maharashtra_heritage_client.dart';

/// Finish step for OpenCode+Sculta generation runs: uploads the GLB to
/// Serverpod Storage via `view3d.uploadGeneration` and prints the public
/// URL (last line).
///
/// Usage:
///   dart run tool/finish_generation.dart --job-id <id> --glb <path.glb>
///     [--api-url http://localhost:8080/] [--secret <worker-secret>]
// Secret resolution: --secret, then $HERITAGE_WORKER_SECRET, then the
// FastAPI project's main/.env (local worker machine only).
Future<void> main(List<String> args) async {
  String? arg(String name) {
    final i = args.indexOf(name);
    return (i >= 0 && i + 1 < args.length) ? args[i + 1] : null;
  }

  final jobId = int.tryParse(arg('--job-id') ?? '');
  final glbPath = arg('--glb');
  if (jobId == null || glbPath == null) {
    stderr.writeln(
      'usage: finish_generation.dart --job-id <id> --glb <path.glb> '
      '[--api-url <url>] [--secret <secret>]',
    );
    exit(2);
  }
  final file = File(glbPath);
  if (!file.existsSync() || file.lengthSync() == 0) {
    stderr.writeln('GLB not found or empty: $glbPath');
    exit(2);
  }

  final apiUrl = arg('--api-url') ?? 'http://localhost:8080/';
  final secret = arg('--secret') ?? _secretFromEnvOrFile();
  final bytes = await file.readAsBytes();

  final client = Client(
    apiUrl.endsWith('/') ? apiUrl : '$apiUrl/',
    connectionTimeout: const Duration(minutes: 5),
  );
  try {
    final url = await client.view3d.uploadGeneration(
      jobId,
      fileName: file.uri.pathSegments.last,
      fileData: ByteData.sublistView(bytes),
      workerSecret: secret,
    );
    print(url);
  } finally {
    client.close();
  }
}

String? _secretFromEnvOrFile() {
  final env = Platform.environment['HERITAGE_WORKER_SECRET'];
  if (env != null && env.isNotEmpty) return env;
  final envFile = File(
    '/home/bhavesh/Desktop/maharashtra_heritage_site/main/.env',
  );
  if (!envFile.existsSync()) return null;
  for (final line in envFile.readAsLinesSync()) {
    if (line.startsWith('HERITAGE_WORKER_SECRET=')) {
      return line.substring('HERITAGE_WORKER_SECRET='.length).trim();
    }
  }
  return null;
}

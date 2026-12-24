import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

/// Media storage on Serverpod Storage (`public` bucket) — locally the
/// embedded-PostgreSQL `DatabaseCloudStorage` fallback registered in
/// `server.dart`, on Serverpod Cloud the managed file storage.
///
/// Replaces the old Cloudinary upload: no external credentials needed, and
/// `publicDownloadUrl` gives the same stable URL shape callers stored before.
abstract final class MediaService {
  static String slugify(String name) {
    final s = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    if (s.isEmpty) return 'site';
    return s.length > 60 ? s.substring(0, 60) : s;
  }

  static String _safeFileName(String filename) {
    final safe = filename
        .split('/')
        .last
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return safe.isEmpty ? 'file' : safe;
  }

  /// Store bytes under `folder/` with a unique `<timestamp>-<filename>` path.
  /// Returns {'url': public URL, 'public_id': storage path}.
  static Future<Map<String, String>> storeMedia(
    Session session,
    List<int> bytes,
    String filename,
    String kind, {
    String folder = 'heritage_contributions',
  }) {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    return storeMediaAtPath(
      session,
      bytes,
      '$folder/$stamp-${_safeFileName(filename)}',
    );
  }

  /// Store bytes at an exact storage path (overwrites if present) and
  /// return its public URL. Used for deterministic paths (generated GLBs,
  /// legacy-media migration).
  static Future<Map<String, String>> storeMediaAtPath(
    Session session,
    List<int> bytes,
    String path,
  ) async {
    final data = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    await session.storage.storeFile(
      storageId: 'public',
      path: path,
      byteData: ByteData.sublistView(data),
    );
    final url = await session.storage.publicDownloadUrl(
      storageId: 'public',
      path: path,
    );
    return {'url': url.toString(), 'public_id': path};
  }
}

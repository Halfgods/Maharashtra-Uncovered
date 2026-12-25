import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'media_service.dart';
import 'verify_service.dart';

/// Contributions endpoint — Dart port of FastAPI `POST/GET /contributions`.
/// Fully automatic AI verification (no human check): any failed check ->
/// nothing stored, rejection detail returned.
class ContributionsEndpoint extends Endpoint {
  static const _imageExts = {'.jpg', '.jpeg', '.png', '.webp'};
  static const _videoExts = {'.mp4', '.mov', '.webm', '.mkv'};
  // 10 MB matches the Flutter client's own upload cap and keeps endpoint
  // payloads (ByteData over JSON) comfortably inside maxRequestSize.
  static const _maxImageBytes = 10 * 1024 * 1024;
  static const _maxVideoBytes = 10 * 1024 * 1024;

  Future<ContributionResult> submit(
    Session session, {
    required int siteId,
    required String contributorName,
    required String contributorEmail,
    required String text,
    required String fileName,
    required ByteData fileData,
  }) async {
    final site = await HeritageSite.db.findById(session, siteId);
    if (site == null) {
      return ContributionResult(
        passed: false,
        failedChecks: const ['site_not_found'],
        detail: 'site not found: $siteId',
      );
    }

    final bytes = fileData.buffer.asUint8List(
      fileData.offsetInBytes,
      fileData.lengthInBytes,
    );
    final ext = _extension(fileName);

    final String kind;
    final Uint8List checkBytes;
    if (_imageExts.contains(ext)) {
      kind = 'image';
      if (bytes.length > _maxImageBytes) {
        return ContributionResult(
          passed: false,
          failedChecks: const ['file_too_large'],
          detail: 'image too large (max 10MB)',
        );
      }
      checkBytes = bytes;
    } else if (_videoExts.contains(ext)) {
      kind = 'video';
      if (bytes.length > _maxVideoBytes) {
        return ContributionResult(
          passed: false,
          failedChecks: const ['file_too_large'],
          detail: 'video too large (max 10MB)',
        );
      }
      try {
        checkBytes = await _extractVideoFrame(bytes, ext);
      } catch (e) {
        return ContributionResult(
          passed: false,
          failedChecks: const ['video_frame'],
          detail: 'could not read video frame: $e',
        );
      }
    } else {
      return ContributionResult(
        passed: false,
        failedChecks: const ['unsupported_file_type'],
        detail: 'unsupported file type: ${ext.isEmpty ? 'unknown' : ext}',
      );
    }

    final Map<String, dynamic> checks;
    try {
      checks = await VerifyService.verifyContribution(site, checkBytes, text);
    } on FormatException catch (e) {
      return ContributionResult(
        passed: false,
        failedChecks: const ['undecodable_image'],
        detail: '$e',
      );
    } catch (e) {
      return ContributionResult(
        passed: false,
        failedChecks: const ['verification_failed'],
        detail: 'verification failed to run: $e',
      );
    }

    if (checks['passed'] != true) {
      // NOTE: rejection email (SMTP) exists in the Python version; porting
      // it is deferred — the detail below carries the same information.
      return ContributionResult(
        passed: false,
        failedChecks: (checks['failed'] as List).map((e) => '$e').toList(),
        detail: 'contribution failed AI verification and was removed',
        rejectionEmail: 'not_configured',
      );
    }

    final Map<String, String> stored;
    try {
      stored = await MediaService.storeMedia(session, bytes, fileName, kind);
    } catch (e) {
      return ContributionResult(
        passed: false,
        failedChecks: const ['media_upload_failed'],
        detail: 'media upload failed: $e',
      );
    }

    final saved = await Contribution.db.insertRow(
      session,
      Contribution(
        siteId: siteId,
        siteName: site.name,
        type: kind,
        mediaUrl: stored['url']!,
        mediaPublicId: stored['public_id'],
        text: text,
        contributorName: contributorName,
        contributorEmail: contributorEmail,
        status: 'approved',
        checksJson: jsonEncode(checks),
        createdAt: DateTime.now().toUtc(),
      ),
    );

    return ContributionResult(
      passed: true,
      contribution: saved,
      failedChecks: const [],
      detail: 'approved',
    );
  }

  /// Public copies never leak the contributor's email or the raw AI check
  /// details stored alongside the row.
  static Contribution _publicCopy(Contribution c) =>
      c.copyWith(contributorEmail: '', checksJson: '{}');

  /// All approved contributions (port of `GET /contributions`).
  Future<List<Contribution>> listAll(Session session) async {
    final rows = await Contribution.db.find(
      session,
      orderBy: (t) => t.createdAt.desc(),
    );
    return rows.map(_publicCopy).toList();
  }

  /// Contributions for one site.
  Future<List<Contribution>> listBySite(Session session, int siteId) async {
    final rows = await Contribution.db.find(
      session,
      where: (t) => t.siteId.equals(siteId),
      orderBy: (t) => t.createdAt.desc(),
    );
    return rows.map(_publicCopy).toList();
  }

  static String _extension(String fileName) {
    final lower = fileName.toLowerCase();
    final dot = lower.lastIndexOf('.');
    return dot == -1 ? '' : lower.substring(dot);
  }

  /// First-second frame of an uploaded video via ffmpeg (port of Python
  /// `extract_video_frame`). Throws when ffmpeg is unavailable/fails.
  static Future<Uint8List> _extractVideoFrame(
    Uint8List bytes,
    String ext,
  ) async {
    final dir = await Directory.systemTemp.createTemp('heritage_vid_');
    final inFile = File('${dir.path}/in$ext');
    final outFile = File('${dir.path}/frame.jpg');
    try {
      await inFile.writeAsBytes(bytes);
      final result = await Process.run(
        'ffmpeg',
        [
          '-y',
          '-ss',
          '1',
          '-i',
          inFile.path,
          '-frames:v',
          '1',
          outFile.path,
        ],
        stdoutEncoding: null,
        stderrEncoding: null,
      ).timeout(const Duration(seconds: 120));
      if (result.exitCode != 0 || !outFile.existsSync()) {
        throw StateError('ffmpeg exit ${result.exitCode}');
      }
      return await outFile.readAsBytes();
    } finally {
      try {
        await dir.delete(recursive: true);
      } catch (_) {}
    }
  }
}

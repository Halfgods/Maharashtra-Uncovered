import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

/// Sharp high-resolution checkerboard PNG: passes blur + resolution checks.
Uint8List _sharpPng() {
  final image = img.Image(width: 600, height: 600);
  for (var y = 0; y < 600; y++) {
    for (var x = 0; x < 600; x++) {
      final black = ((x ~/ 8) + (y ~/ 8)) % 2 == 0;
      image.setPixelRgb(
        x,
        y,
        black ? 0 : 255,
        black ? 0 : 255,
        black ? 0 : 255,
      );
    }
  }
  return img.encodePng(image);
}

void main() {
  withServerpod('Given Contributions endpoint', (sessionBuilder, endpoints) {
    // Run offline: GNANI_API_KEY= GEMINI_API_KEY= dart test ...
    // (empty env values disable the python .env fallback in AppConfig).

    test('when text is abusive then rejected and nothing stored', () async {
      await endpoints.places.seedIfEmpty(sessionBuilder);
      final site = await endpoints.places.getByName(
        sessionBuilder,
        'Ajanta Caves',
      );

      final res = await endpoints.contributions.submit(
        sessionBuilder,
        siteId: site!.id!,
        contributorName: 'Test User',
        contributorEmail: 'test@example.com',
        text: 'chutiya place, bore kar diya',
        fileName: 'photo.png',
        fileData: ByteData.sublistView(_sharpPng()),
      );

      expect(res.passed, isFalse);
      expect(res.failedChecks, contains('abusive_text'));
      expect(res.contribution, isNull);

      final all = await endpoints.contributions.listAll(sessionBuilder);
      expect(all, isEmpty);
    });

    test('when image undecodable then rejected', () async {
      await endpoints.places.seedIfEmpty(sessionBuilder);
      final site = await endpoints.places.getByName(
        sessionBuilder,
        'Ajanta Caves',
      );

      final res = await endpoints.contributions.submit(
        sessionBuilder,
        siteId: site!.id!,
        contributorName: 'Test User',
        contributorEmail: 'test@example.com',
        text: 'Beautiful caves, loved the paintings!',
        fileName: 'photo.jpg',
        fileData: ByteData.sublistView(Uint8List.fromList([1, 2, 3, 4])),
      );

      expect(res.passed, isFalse);
      expect(res.failedChecks, contains('undecodable_image'));
    });

    test('when file type unsupported then rejected', () async {
      await endpoints.places.seedIfEmpty(sessionBuilder);
      final site = await endpoints.places.getByName(
        sessionBuilder,
        'Ajanta Caves',
      );

      final res = await endpoints.contributions.submit(
        sessionBuilder,
        siteId: site!.id!,
        contributorName: 'Test User',
        contributorEmail: 'test@example.com',
        text: 'Beautiful caves, loved the paintings!',
        fileName: 'notes.txt',
        fileData: ByteData.sublistView(_sharpPng()),
      );

      expect(res.passed, isFalse);
      expect(res.failedChecks, contains('unsupported_file_type'));
    });
  });
}

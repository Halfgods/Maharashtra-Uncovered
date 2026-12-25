import 'package:maharashtra_heritage_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given View3d endpoint', (sessionBuilder, endpoints) {
    test('when site has sketchfab then model_type is sketchfab', () async {
      await endpoints.places.seedIfEmpty(sessionBuilder);
      final ajanta = await endpoints.places.getByName(
        sessionBuilder,
        'Ajanta Caves',
      );
      final res = await endpoints.view3d.get(sessionBuilder, ajanta!.id!);
      expect(res.modelType, 'sketchfab');
      expect(res.embedUrl, contains('/models/'));
      expect(res.embedUrl, contains('/embed'));
    });

    // Korigad Fort has neither a Sketchfab model nor a generated GLB in
    // the seed data (Bhaja Caves gained a generated GLB in the Mongo sync).
    // Run tests with HERITAGE_ENABLE_GENERATION= (empty) so the laptop's
    // main/.env fallback cannot enable live generation here.
    test(
      'when site has no model and generation disabled then unavailable',
      () async {
        await endpoints.places.seedIfEmpty(sessionBuilder);
        final site = await endpoints.places.getByName(
          sessionBuilder,
          'Korigad Fort',
        );
        final res = await endpoints.view3d.get(sessionBuilder, site!.id!);
        expect(res.modelType, 'unavailable');
      },
    );

    test('when generation completes then glb serves', () async {
      await endpoints.places.seedIfEmpty(sessionBuilder);
      final site = await endpoints.places.getByName(
        sessionBuilder,
        'Korigad Fort',
      );

      final session = sessionBuilder.build();
      final now = DateTime.now().toUtc();
      final job = await GenerationJob.db.insertRow(
        session,
        GenerationJob(
          siteId: site!.id!,
          status: 'generating',
          createdAt: now,
          updatedAt: now,
        ),
      );

      final denied = await endpoints.view3d.completeGeneration(
        sessionBuilder,
        job.id!,
        'https://res.cloudinary.com/test/heritage/korigad.glb',
      );
      expect(denied, isFalse);

      final ok = await endpoints.view3d.completeGeneration(
        sessionBuilder,
        job.id!,
        'https://res.cloudinary.com/test/heritage/korigad.glb',
        workerSecret: 'test-worker-secret',
      );
      expect(ok, isTrue);

      final res = await endpoints.view3d.get(sessionBuilder, site.id!);
      expect(res.modelType, 'glb');
      expect(res.url, contains('korigad.glb'));
      expect(res.format, 'glb');
    });

    test(
      'when watching a ready site then first stream event is ready',
      () async {
        await endpoints.places.seedIfEmpty(sessionBuilder);
        final ajanta = await endpoints.places.getByName(
          sessionBuilder,
          'Ajanta Caves',
        );
        final first = await endpoints.view3d
            .watch(sessionBuilder, ajanta!.id!)
            .first
            .timeout(const Duration(seconds: 30));
        expect(first.modelType, 'sketchfab');
      },
    );
  });
}

import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Places endpoint', (sessionBuilder, endpoints) {
    test('when seeding empty db then 73 sites are inserted', () async {
      final inserted = await endpoints.places.seedIfEmpty(sessionBuilder);
      expect(inserted, 73);

      // Seeding again is a no-op.
      final again = await endpoints.places.seedIfEmpty(sessionBuilder);
      expect(again, 0);
    });

    test('when getting all then list contains Ajanta and Sinhagad', () async {
      await endpoints.places.seedIfEmpty(sessionBuilder);

      final all = await endpoints.places.getAll(sessionBuilder);
      expect(all.length, 73);
      expect(all.map((s) => s.name), contains('Ajanta Caves'));
      expect(all.map((s) => s.name), contains('Sinhagad Fort'));

      final ajanta = all.firstWhere((s) => s.name == 'Ajanta Caves');
      expect(ajanta.lat, closeTo(20.5519, 0.01));
      expect(ajanta.sketchfabModel, isNotNull);
    });

    test(
      'when looking up by name (partial, any case) then site found',
      () async {
        await endpoints.places.seedIfEmpty(sessionBuilder);

        final found = await endpoints.places.getByName(
          sessionBuilder,
          'ajanta',
        );
        expect(found, isNotNull);
        expect(found!.name, 'Ajanta Caves');

        final byId = await endpoints.places.getById(sessionBuilder, found.id!);
        expect(byId!.id, found.id);
      },
    );

    test(
      'when syncing then generated GLBs from Mongo export are present',
      () async {
        await endpoints.places.seedIfEmpty(sessionBuilder);

        final processed = await endpoints.places.syncSites(sessionBuilder);
        expect(processed, 73);

        final all = await endpoints.places.getAll(sessionBuilder);
        expect(all.length, 73);

        // Sinhagad's Cloudinary GLB 404s, so the embedded seed nulls it on
        // purpose (see seed_data.dart); Lohagad keeps a live generated GLB.
        final lohagad = all.firstWhere((s) => s.name == 'Lohagad Fort');
        expect(lohagad.generated3dModel, isNotNull);
        expect(lohagad.mongoId, isNotNull);

        final sinhagad = all.firstWhere((s) => s.name == 'Sinhagad Fort');
        expect(sinhagad.mongoId, isNotNull);
      },
    );
  });
}

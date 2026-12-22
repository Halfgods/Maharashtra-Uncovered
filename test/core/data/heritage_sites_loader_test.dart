import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/data/heritage_sites_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads all heritage sites with mapped categories and icons', () async {
    final sites = await loadHeritageSites();

    expect(sites.length, 73);
    expect(sites.map((s) => s.id).toSet().length, sites.length);
    expect(sites.first.name, 'Raigad Fort');
    expect(
      sites.any(
        (s) => s.name == 'Gateway of India' && s.image.startsWith('assets/'),
      ),
      isTrue,
    );

    for (final site in sites) {
      expect(site.name, isNotEmpty);
      expect([
        'Fort',
        'Temple',
        'Culture',
        'Heritage',
        'Monument',
        'Historical Site',
      ], contains(site.category));
      expect(site.latitude, inInclusiveRange(15.5, 22.2));
      expect(site.longitude, inInclusiveRange(72.5, 80.9));
      expect(iconAssetForCategory(site.category), startsWith('assets/icons/'));
    }
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/features/hidden/nearby_places.dart';

void main() {
  test('ranks places nearest first and applies the limit', () {
    final ranked = nearestPlaces(mapPlaces, 19.0436, 72.8178, limit: 3);

    expect(ranked.map((item) => item.place.id), [
      'bandra-fort',
      'siddhivinayak-temple',
      'gateway-of-india',
    ]);
    expect(ranked.first.meters, closeTo(0, 0.001));
    expect(ranked[1].meters, closeTo(3246, 10));
    expect(nearestPlaces(mapPlaces, 19.0436, 72.8178, limit: 1), hasLength(1));
  });
}

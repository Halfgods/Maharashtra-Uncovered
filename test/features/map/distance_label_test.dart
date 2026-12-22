import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/features/map/distance_label.dart';

void main() {
  test('formats metres and kilometres', () {
    expect(formatDistance(0), '0 m');
    expect(formatDistance(842.4), '842 m');
    expect(formatDistance(2840), '2.8 km');
    expect(formatDistance(18420), '18 km');
  });
}

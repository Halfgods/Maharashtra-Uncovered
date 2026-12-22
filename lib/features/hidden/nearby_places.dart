import 'package:geolocator/geolocator.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';

typedef Coordinates = ({double latitude, double longitude});

class NearbyPlace {
  const NearbyPlace(this.place, this.meters);

  final HeritagePlace place;
  final double meters;
}

/// Ranks places by geodesic distance from the given coordinates.
List<NearbyPlace> nearestPlaces(
  Iterable<HeritagePlace> places,
  double latitude,
  double longitude, {
  int? limit,
}) {
  final ranked = [
    for (final place in places)
      NearbyPlace(
        place,
        Geolocator.distanceBetween(
          latitude,
          longitude,
          place.latitude,
          place.longitude,
        ),
      ),
  ]..sort((a, b) => a.meters.compareTo(b.meters));
  return limit == null || ranked.length <= limit
      ? ranked
      : ranked.sublist(0, limit);
}

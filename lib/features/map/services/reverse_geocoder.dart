import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

/// Looks up the address for a position via OpenStreetMap Nominatim,
/// throttled to one request per 3 seconds and per 25 metres moved.
class ReverseGeocoder {
  LatLng? _lastPosition;
  DateTime? _lastRequestedAt;
  String? _lastAddress;

  bool shouldLookup(LatLng position) {
    final lastPosition = _lastPosition;
    if (lastPosition != null &&
        _lastAddress != null &&
        _metersBetween(lastPosition, position) < 25) {
      return false;
    }
    final lastRequestedAt = _lastRequestedAt;
    if (lastRequestedAt != null &&
        DateTime.now().difference(lastRequestedAt) <
            const Duration(seconds: 3)) {
      return false;
    }
    return true;
  }

  Future<String?> lookup(LatLng position) async {
    _lastPosition = position;
    _lastRequestedAt = DateTime.now();
    try {
      final response = await http
          .get(
            Uri.https('nominatim.openstreetmap.org', '/reverse', {
              'format': 'jsonv2',
              'lat': position.latitude.toString(),
              'lon': position.longitude.toString(),
              'zoom': '18',
              'addressdetails': '1',
            }),
            headers: const {'User-Agent': 'maharashtra_uncovered/1.0'},
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final address = json['display_name'] as String?;
      if (address != null) _lastAddress = address;
      return address;
    } catch (error) {
      debugPrint('Reverse geocoding failed: $error');
      return null;
    }
  }

  double _metersBetween(LatLng a, LatLng b) {
    final dx = (b.longitude - a.longitude) *
        111320 *
        cos(a.latitude * pi / 180);
    final dy = (b.latitude - a.latitude) * 111320;
    return sqrt(dx * dx + dy * dy);
  }
}

import 'package:geolocator/geolocator.dart';

/// Calicut city centre, used when location is off.
const calicut = (lat: 11.2588, lng: 75.7804);

class LocationService {
  static ({double lat, double lng})? debugOverride;

  /// "While using the app" is enough for the feed and map.
  static Future<({double lat, double lng})> current() async {
    if (debugOverride != null) return debugOverride!;
    try {
      return await _currentInternal().timeout(const Duration(seconds: 4));
    } catch (_) {
      return calicut;
    }
  }

  static Future<({double lat, double lng})> _currentInternal() async {
    if (!await Geolocator.isLocationServiceEnabled()) return calicut;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      return calicut;
    }
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    return (lat: p.latitude, lng: p.longitude);
  }

  /// Position updates while the Tap & Talk screen is open (arrival and leaving).
  static Stream<Position> watch() => Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 15,
        ),
      );
}

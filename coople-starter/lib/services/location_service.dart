import 'package:geolocator/geolocator.dart';

/// Calicut city centre, used when location is off.
const calicut = (lat: 11.2588, lng: 75.7804);

class LocationService {
  /// "While using the app" is enough for the feed and map.
  static Future<({double lat, double lng})> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) return calicut;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return calicut;
    final p = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
    return (lat: p.latitude, lng: p.longitude);
  }

  /// Position updates while the Tap & Talk screen is open (arrival and leaving the venue).
  /// Background arrival alerts use OS geofencing ("location always"), asked for only when
  /// someone joins their first meetup.
  static Stream<Position> watch() => Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 15),
      );
}

import 'dart:async';

import 'package:geolocator/geolocator.dart';

import 'location_service.dart';

/// Background venue geofence helper.
///
/// Follows spec privacy rule: never requests "Location always" during onboarding.
/// Only asks for background/always location once the user books/joins a meetup,
/// so venue arrival & leaving detection can run automatically on the meetup day.
class GeofenceService {
  StreamSubscription<Position>? _sub;

  /// Prompts for "Always" location permission only when a user joins a meetup.
  Future<bool> ensureBackgroundPermissionWhenBooked() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return false;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.whileInUse) {
        perm = await Geolocator.requestPermission();
      }
      return perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  }

  /// Watches user distance to a target venue (150 m arrival / > 200 m leave).
  void watchMeetupZone({
    required double venueLat,
    required double venueLng,
    required void Function(double metersFromVenue) onDistanceChanged,
  }) {
    _sub?.cancel();
    _sub = LocationService.watch().listen((pos) {
      final meters = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        venueLat,
        venueLng,
      );
      onDistanceChanged(meters);
    });
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }
}

import 'dart:math';

class ProximityService {
  static const double subThreeMeterThresholdRssi = -68.0;

  // Calculates approximate BLE RSSI based on free-space path loss
  static int calculateRssi(double distanceMeters) {
    final d = max(0.5, distanceMeters);
    final rssi = (-42 - 22 * (log(d) / ln10)).round();
    return rssi;
  }

  // Generates 90-second Ephemeral Proximity Token
  static String generateEphemeralToken(String sessionKey) {
    final epoch = DateTime.now().millisecondsSinceEpoch ~/ 90000;
    final seed = '$sessionKey-$epoch';
    var hash = 0;
    for (var i = 0; i < seed.length; i++) {
      hash = ((hash << 5) - hash) + seed.codeUnitAt(i);
      hash &= 0xFFFFFFFF;
    }
    final hex = hash.abs().toRadixString(16).padLeft(8, '0');
    return '0x$hex-c001-f9b3';
  }

  // Generates 4-digit mutual optical PIN
  static String generateOpticalPin() {
    return '4829';
  }

  // Verifies multi-peer quorum for 1 on 1, 2M+2F Quads, and Equal Group Meets
  static bool verifyClusterQuorum({
    required List<double> peerDistances,
    double thresholdMeters = 3.0,
  }) {
    if (peerDistances.isEmpty) return false;
    return peerDistances.every((d) => d <= thresholdMeters);
  }
}

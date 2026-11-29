import 'dart:async';

import 'package:flutter_ble_peripheral/flutter_ble_peripheral.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

enum Closeness { far, nearby, veryClose }

/// Bluetooth closeness between meetup members.
///
/// Each phone advertises its server-issued token as a Bluetooth *service UUID*
/// (the only custom data iPhone allows in an advertisement) and scans for the
/// tokens of members who have arrived. Tokens rotate every 10 minutes and mean
/// nothing outside the server, so nobody can track a phone with them.
///
/// The app must stay open on this screen: iPhone limits Bluetooth in the background.
class ProximityService {
  final _peripheral = FlutterBlePeripheral();
  StreamSubscription<List<ScanResult>>? _scanSub;
  final _rssi = <String, _Reading>{};
  final _controller = StreamController<Map<String, Closeness>>.broadcast();

  /// token -> closeness, for every member token currently heard.
  Stream<Map<String, Closeness>> get closeness => _controller.stream;

  Future<void> advertise(String myToken) async {
    await _peripheral.stop();
    await _peripheral.start(
      advertiseData: AdvertiseDataCore(
        serviceUuid: myToken,
      ),
    );
  }

  Future<void> scanFor(List<String> memberTokens) async {
    await _scanSub?.cancel();
    if (memberTokens.isEmpty) return;
    final wanted = memberTokens.map(Guid.new).toList();
    _scanSub = FlutterBluePlus.onScanResults.listen((results) {
      for (final r in results) {
        for (final g in r.advertisementData.serviceUuids) {
          final t = memberTokens.firstWhere(
            (x) => Guid(x) == g,
            orElse: () => '',
          );
          if (t.isNotEmpty) {
            _rssi[t] = _Reading(r.rssi, DateTime.now(), _rssi[t]);
          }
        }
      }
      _emit();
    });
    await FlutterBluePlus.startScan(
      withServices: wanted,
      continuousUpdates: true,
      removeIfGone: const Duration(seconds: 6),
    );
  }

  /// True when [token] has read "very close" for 3 seconds in a row (~5 m).
  bool steadyVeryClose(String token) {
    final r = _rssi[token];
    return r != null &&
        r.veryCloseSince != null &&
        DateTime.now().difference(r.veryCloseSince!) >=
            const Duration(seconds: 3);
  }

  void _emit() {
    final now = DateTime.now();
    _controller.add({
      for (final e in _rssi.entries)
        if (now.difference(e.value.at) < const Duration(seconds: 6))
          e.key: e.value.closeness,
    });
  }

  Future<void> stop() async {
    await _scanSub?.cancel();
    _scanSub = null;
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {}
    try {
      await _peripheral.stop();
    } catch (_) {}
  }

  void dispose() {
    stop();
    _controller.close();
  }
}

class _Reading {
  _Reading(this.rssi, this.at, _Reading? previous) {
    closeness = rssi >= -65
        ? Closeness.veryClose
        : (rssi >= -80 ? Closeness.nearby : Closeness.far);
    veryCloseSince = closeness == Closeness.veryClose
        ? (previous?.veryCloseSince ?? at)
        : null;
  }

  final int rssi;
  final DateTime at;
  late final Closeness closeness;
  late final DateTime? veryCloseSince;
}

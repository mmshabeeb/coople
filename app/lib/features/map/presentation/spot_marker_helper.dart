import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Loads, resizes, and caches custom category [BitmapDescriptor] markers
/// from `assets/icons/spots/` so they don't reload on every camera move.
class SpotMarkerHelper {
  SpotMarkerHelper();

  static const String _basePath = 'assets/icons/spots/';

  static const Map<String, String> _categoryAssets = {
    'restaurant': '${_basePath}cafe_icon.png',
    'cafe': '${_basePath}cafe_icon.png',
    'turf': '${_basePath}turf_icon.png',
    'sports': '${_basePath}turf_icon.png',
    'beach': '${_basePath}beach_icon.png',
    'outdoor': '${_basePath}beach_icon.png',
    'park': '${_basePath}park_icon.png',
    'hangout': '${_basePath}park_icon.png',
  };

  static const String _defaultAsset = '${_basePath}default_spot.png';

  final Map<String, BitmapDescriptor> _cache = {};
  bool _preloaded = false;

  bool get isReady => _preloaded;

  /// Pre-caches all spot category icons into [BitmapDescriptor]s.
  /// Call once from `initState` (or `didChangeDependencies`).
  Future<void> preload({double devicePixelRatio = 2.0}) async {
    if (_preloaded) return;
    final targetPx = (48 * devicePixelRatio).round().clamp(90, 120);

    final uniquePaths = <String>{
      ..._categoryAssets.values,
      _defaultAsset,
    };

    final loadedByPath = <String, BitmapDescriptor>{};
    for (final path in uniquePaths) {
      loadedByPath[path] = await _loadResizedBitmap(path, targetPx);
    }

    for (final entry in _categoryAssets.entries) {
      _cache[entry.key] = loadedByPath[entry.value]!;
    }
    _cache['default'] = loadedByPath[_defaultAsset]!;
    _preloaded = true;
  }

  /// Returns the cached [BitmapDescriptor] for [category], falling back to
  /// `default_spot.png` (or [BitmapDescriptor.defaultMarker] before preload).
  BitmapDescriptor iconFor(String category) {
    final key = category.trim().toLowerCase();
    return _cache[key] ?? _cache['default'] ?? BitmapDescriptor.defaultMarker;
  }

  Future<BitmapDescriptor> _loadResizedBitmap(
    String assetPath,
    int targetWidth,
  ) async {
    final data = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: targetWidth,
      targetHeight: targetWidth,
    );
    final frame = await codec.getNextFrame();
    final byteData = await frame.image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    frame.image.dispose();
    codec.dispose();
    return BitmapDescriptor.bytes(byteData!.buffer.asUint8List());
  }
}

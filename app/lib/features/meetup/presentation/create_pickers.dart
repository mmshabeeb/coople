import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_icons.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../../../services/location_service.dart';

class VibeInterestSelection {
  const VibeInterestSelection({required this.vibeId, this.interestId});

  final int vibeId;
  final int? interestId;
}

class SpotLocationSelection {
  const SpotLocationSelection({required this.venueId, this.spotId});

  final int venueId;
  final int? spotId;
}

class VibeInterestPickerPage extends StatefulWidget {
  const VibeInterestPickerPage({
    super.key,
    required this.vibes,
    required this.interests,
    required this.initialVibeId,
    this.initialInterestId,
  });

  final List<Vibe> vibes;
  final List<Interest> interests;
  final int initialVibeId;
  final int? initialInterestId;

  @override
  State<VibeInterestPickerPage> createState() => _VibeInterestPickerPageState();
}

class _VibeInterestPickerPageState extends State<VibeInterestPickerPage> {
  late int _vibeId;
  int? _interestId;

  @override
  void initState() {
    super.initState();
    _vibeId = widget.initialVibeId;
    _interestId = widget.initialInterestId;
  }

  IconData _interestIcon(String category) {
    return switch (category.toLowerCase()) {
      'food' => Icons.restaurant_rounded,
      'music' => Icons.music_note_rounded,
      'sports' => Icons.sports_soccer_rounded,
      'movies' => Icons.movie_rounded,
      'travel' => Icons.explore_rounded,
      _ => Icons.auto_awesome_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  CoopleBackButton(
                    size: 44,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CURATED BY COOPLE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          'Pick vibe & interest',
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'VIBES',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: CoopleColors.muted,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.vibes.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.80,
                      ),
                      itemBuilder: (context, index) {
                        final v = widget.vibes[index];
                        final selected = v.id == _vibeId;
                        final vibeColor = CoopleSvgPaths.vibeColor(v.icon);
                        return InkWell(
                          key: Key('picker_vibe_${v.id}'),
                          onTap: () => setState(() => _vibeId = v.id),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? CoopleColors.selectedBg
                                  : CoopleColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? CoopleColors.pink
                                    : CoopleColors.border,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: vibeColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: CoopleIcon(
                                    svgPath: CoopleSvgPaths.vibePath(v.icon),
                                    size: 20,
                                    color: CoopleColors.bg,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  v.name,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: CoopleColors.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    if (widget.interests.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'INTEREST (OPTIONAL)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: CoopleColors.muted,
                              letterSpacing: 0.4,
                            ),
                          ),
                          if (_interestId != null)
                            InkWell(
                              onTap: () => setState(() => _interestId = null),
                              child: const Text(
                                'Clear',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.peach,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: widget.interests.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 0.80,
                        ),
                        itemBuilder: (context, index) {
                          final item = widget.interests[index];
                          final selected = item.id == _interestId;
                          return InkWell(
                            key: Key('picker_interest_${item.id}'),
                            onTap: () => setState(() {
                              _interestId = selected ? null : item.id;
                            }),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? CoopleColors.selectedBg
                                    : CoopleColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? CoopleColors.pink
                                      : CoopleColors.border,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? CoopleColors.pink
                                          : CoopleColors.border,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      _interestIcon(item.category),
                                      size: 18,
                                      color: selected
                                          ? CoopleColors.bg
                                          : CoopleColors.text,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.name,
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: CoopleColors.text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: const BoxDecoration(
                color: CoopleColors.surfaceLow,
                border: Border(top: BorderSide(color: CoopleColors.border)),
              ),
              child: CooplePrimaryButton(
                key: const Key('picker_vibe_confirm_btn'),
                label: 'Confirm vibe & interest',
                onPressed: () => Navigator.of(context).pop(
                  VibeInterestSelection(
                    vibeId: _vibeId,
                    interestId: _interestId,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SpotLocationPickerPage extends StatefulWidget {
  const SpotLocationPickerPage({
    super.key,
    required this.venues,
    required this.spotsByVenue,
    required this.initialVenueId,
    this.initialSpotId,
  });

  final List<Venue> venues;
  final Map<int, List<VenueSpot>> spotsByVenue;
  final int initialVenueId;
  final int? initialSpotId;

  @override
  State<SpotLocationPickerPage> createState() => _SpotLocationPickerPageState();
}

class _SpotLocationPickerPageState extends State<SpotLocationPickerPage> {
  late int _venueId;
  int? _spotId;
  GoogleMapController? _mapCtrl;
  bool _locating = false;
  String? _gpsNote;

  @override
  void initState() {
    super.initState();
    _venueId = widget.initialVenueId;
    _spotId = widget.initialSpotId;
  }

  ({Color color, IconData icon}) _venueStyle(String type) {
    return switch (type.toLowerCase()) {
      'cafe' => (color: const Color(0xFFFFB58F), icon: Icons.local_cafe_rounded),
      'restaurant' => (
        color: const Color(0xFFF0508A),
        icon: Icons.restaurant_rounded
      ),
      'park' => (color: const Color(0xFF7EE0B0), icon: Icons.park_rounded),
      'beach' => (
        color: const Color(0xFF70C4FF),
        icon: Icons.beach_access_rounded
      ),
      'turf' => (
        color: const Color(0xFFB79CFF),
        icon: Icons.sports_soccer_rounded
      ),
      'start_point' => (
        color: const Color(0xFFFFD166),
        icon: Icons.directions_car_rounded
      ),
      _ => (color: CoopleColors.peach, icon: Icons.place_rounded),
    };
  }

  Future<void> _openGpsLocation() async {
    setState(() {
      _locating = true;
      _gpsNote = null;
    });
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      final pos = await LocationService.current();
      await _mapCtrl?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: LatLng(pos.lat, pos.lng), zoom: 14.2),
        ),
      );
      if (mounted) {
        setState(() {
          _gpsNote = 'Centered on your GPS location (${pos.lat.toStringAsFixed(3)}, ${pos.lng.toStringAsFixed(3)})';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _gpsNote = 'Showing Calicut spots on map';
        });
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedSpots = widget.spotsByVenue[_venueId] ?? const [];
    final activeSpot = selectedSpots.isEmpty
        ? null
        : selectedSpots.firstWhere(
            (s) => s.id == _spotId,
            orElse: () => selectedSpots.first,
          );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  CoopleBackButton(
                    size: 44,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CALICUT SPOTS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          'Spot by location',
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const Key('picker_gps_btn'),
                    onPressed: _locating ? null : _openGpsLocation,
                    icon: const Icon(Icons.my_location, size: 16),
                    label: Text(_locating ? 'Locating…' : 'Use GPS'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CoopleColors.text,
                      side: const BorderSide(color: CoopleColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 170,
                  width: double.infinity,
                  child: AppConfig.hasMapsApiKey
                      ? GoogleMap(
                          initialCameraPosition: const CameraPosition(
                            target: LatLng(11.2588, 75.7804),
                            zoom: 13.0,
                          ),
                          mapToolbarEnabled: false,
                          zoomControlsEnabled: false,
                          myLocationEnabled: true,
                          myLocationButtonEnabled: false,
                          onMapCreated: (c) => _mapCtrl = c,
                        )
                      : Container(
                          color: const Color(0xFF221236),
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.map_outlined,
                                color: CoopleColors.peach,
                                size: 32,
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Calicut Spots Map',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: CoopleColors.subtext,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
            if (_gpsNote != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _gpsNote!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: CoopleColors.peach,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'REGISTERED SPOTS',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: CoopleColors.muted,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.venues.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.88,
                      ),
                      itemBuilder: (context, index) {
                        final ve = widget.venues[index];
                        final selected = ve.id == _venueId;
                        final st = _venueStyle(ve.type);
                        return InkWell(
                          key: Key('picker_spot_${ve.id}'),
                          onTap: () => setState(() {
                            _venueId = ve.id;
                            _spotId = null;
                          }),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? CoopleColors.selectedBg
                                  : CoopleColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? CoopleColors.pink
                                    : CoopleColors.border,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: st.color,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    st.icon,
                                    size: 19,
                                    color: CoopleColors.bg,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  ve.name,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: CoopleColors.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ve.area,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: CoopleColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    if (selectedSpots.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'MEETING POINT',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CoopleColors.muted,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final sp in selectedSpots)
                            CoopleSelectChip(
                              label: sp.name,
                              pill: true,
                              selected: activeSpot?.id == sp.id,
                              onTap: () => setState(() => _spotId = sp.id),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: const BoxDecoration(
                color: CoopleColors.surfaceLow,
                border: Border(top: BorderSide(color: CoopleColors.border)),
              ),
              child: CooplePrimaryButton(
                key: const Key('picker_spot_confirm_btn'),
                label: 'Confirm spot',
                onPressed: () => Navigator.of(context).pop(
                  SpotLocationSelection(
                    venueId: _venueId,
                    spotId: activeSpot?.id,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

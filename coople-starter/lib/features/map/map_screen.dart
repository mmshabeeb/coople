import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../app/theme.dart';
import '../../app/ui.dart';
import '../../data/models.dart';
import '../../data/repo.dart';
import '../../services/location_service.dart';

/// Pins are venues, never people. The number on a pin = open meetups there.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});
  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _map;
  String mode = 'vibes'; // vibes | my_spots
  int? vibeId;
  List<Vibe> vibes = [];
  List<MapVenue> venues = [];
  MapVenue? selected;

  // Pin colour by vibe id (seeded order: coffee, walk, football, brunch, drive, party, games, sunset)
  static const _hues = [30.0, 150.0, 260.0, 330.0, 200.0, 50.0, 30.0, 15.0];

  @override
  void initState() {
    super.initState();
    ref.read(repoProvider).vibes().then((v) => setState(() => vibes = v));
  }

  Future<void> _reload() async {
    final map = _map;
    if (map == null) return;
    try {
      final b = await map.getVisibleRegion();
      final rows = await ref.read(repoProvider).mapVenues(
            b.southwest.longitude, b.southwest.latitude, b.northeast.longitude, b.northeast.latitude,
            vibeId: mode == 'vibes' ? vibeId : null, onlyMySpots: mode == 'my_spots');
      if (mounted) setState(() => venues = rows);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Set<Marker> get _markers => {
        for (final v in venues)
          Marker(
            markerId: MarkerId('venue_${v.id}'),
            position: LatLng(v.lat, v.lng),
            icon: BitmapDescriptor.defaultMarkerWithHue(
                v.vibeIds.isEmpty ? 0 : _hues[(v.vibeIds.first - 1) % _hues.length]),
            infoWindow: InfoWindow(title: '${v.isMySpot ? '★ ' : ''}${v.name}', snippet: '${v.openMeetups} open meetups'),
            onTap: () => setState(() => selected = v),
          ),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: SegmentedButton<String>(
        segments: const [ButtonSegment(value: 'vibes', label: Text('Vibes')), ButtonSegment(value: 'my_spots', label: Text('My spots'))],
        selected: {mode},
        onSelectionChanged: (s) { setState(() => mode = s.first); _reload(); },
      )),
      body: Stack(children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: LatLng(calicut.lat, calicut.lng), zoom: 13.5),
          myLocationEnabled: true,
          markers: _markers,
          onMapCreated: (c) { _map = c; _reload(); },
          onCameraIdle: _reload,
        ),
        if (mode == 'vibes')
          Positioned(left: 0, right: 0, top: 8, child: SizedBox(
            height: 48,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
              Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(label: const Text('All'), selected: vibeId == null,
                  onSelected: (_) { setState(() => vibeId = null); _reload(); })),
              for (final v in vibes)
                Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(label: Text(v.name), selected: vibeId == v.id,
                    onSelected: (_) { setState(() => vibeId = v.id); _reload(); })),
            ]),
          )),
        if (selected != null)
          Positioned(left: 0, right: 0, bottom: 0, child: _VenueSheet(venue: selected!, onFollow: (f) async {
            await ref.read(repoProvider).followSpot(selected!.id, f);
            _reload();
          })),
      ]),
    );
  }
}

class _VenueSheet extends StatelessWidget {
  const _VenueSheet({required this.venue, required this.onFollow});
  final MapVenue venue;
  final void Function(bool follow) onFollow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: const BoxDecoration(color: C.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(top: BorderSide(color: C.border))),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(venue.name, style: Theme.of(context).textTheme.titleLarge)),
          OutlinedButton(onPressed: () => onFollow(!venue.isMySpot),
              child: Text(venue.isMySpot ? '★ Following' : '☆ Follow spot')),
        ]),
        Text('${venue.type} · ${venue.openMeetups} open meetups', style: const TextStyle(color: C.muted)),
        // TODO: list this venue's meetups (feed_meetups filtered by venue) with seats left by gender
      ]),
    );
  }
}

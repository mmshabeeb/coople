import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models.dart';
import '../../../data/repo.dart';
import '../../../services/location_service.dart';
import '../domain/map_models.dart';

abstract class DiscoveryRepository {
  Future<DiscoverySnapshot> loadExplore(DiscoveryFilterState filters);
  Future<List<MapVenue>> loadVenuesInBounds({
    required double swLat,
    required double swLng,
    required double neLat,
    required double neLng,
    DiscoveryFilterState? filters,
    bool onlyOpenMeetups = false,
  });
  Future<SpotDetailData> loadSpotDetail(int venueId);
  Future<List<SpotProfileItem>> loadSpotProfiles(int venueId);
  Future<List<SpotSummary>> loadMySpots();
  Future<void> setSpotFollow(int venueId, bool follow, {bool notify = true});
  Future<void> setSpotAlertPrefs({
    required int venueId,
    required bool notify,
    required String formatPref,
    required List<String> timePrefs,
  });
}

class RepoDiscoveryRepository implements DiscoveryRepository {
  RepoDiscoveryRepository(this._repo);

  final CoopleRepo _repo;

  @override
  Future<DiscoverySnapshot> loadExplore(DiscoveryFilterState filters) async {
    final pos = await LocationService.current();
    final window = filters.computeDateWindow(DateTime.now());
    final formatTags = filters.formats.map((f) => f.dbValue).toList();

    final results = await Future.wait([
      _repo.vibes(),
      _repo.mapVenues(
        pos.lng - 0.12,
        pos.lat - 0.12,
        pos.lng + 0.12,
        pos.lat + 0.12,
        vibeId: filters.vibeId,
        onlyMySpots: filters.onlyMySpots,
        seatsForMe: filters.seatsForMe,
        dateFrom: window.from,
        dateTo: window.to,
        timeOfDay: filters.timeOfDay?.dbValue,
        formats: formatTags,
        partnerOnly: filters.partnerOnly,
        minHostScore: filters.minHostScore,
        zeroNoShows: filters.zeroNoShows,
      ),
      _repo.feed(
        lat: pos.lat,
        lng: pos.lng,
        radiusKm: filters.radiusKm,
        vibeId: filters.vibeId,
        seatsForMe: filters.seatsForMe,
        dateFrom: window.from,
        dateTo: window.to,
        timeOfDay: filters.timeOfDay?.dbValue,
        formats: formatTags,
        onlyMySpots: filters.onlyMySpots,
        partnerOnly: filters.partnerOnly,
        minHostScore: filters.minHostScore,
        zeroNoShows: filters.zeroNoShows,
        minAge: filters.age22To30 ? 22 : null,
        maxAge: filters.age22To30 ? 30 : null,
      ),
      _repo.mapVenues(
        pos.lng - 0.25,
        pos.lat - 0.25,
        pos.lng + 0.25,
        pos.lat + 0.25,
        seatsForMe: false,
      ),
    ]);

    return DiscoverySnapshot(
      vibes: results[0] as List<Vibe>,
      venues: results[1] as List<MapVenue>,
      meetups: results[2] as List<FeedMeetup>,
      allVenues: results[3] as List<MapVenue>,
    );
  }

  @override
  Future<List<MapVenue>> loadVenuesInBounds({
    required double swLat,
    required double swLng,
    required double neLat,
    required double neLng,
    DiscoveryFilterState? filters,
    bool onlyOpenMeetups = false,
  }) async {
    final f = filters;
    final window = f?.computeDateWindow(DateTime.now());
    final formatTags = f?.formats.map((fmt) => fmt.dbValue).toList();
    return _repo.mapVenues(
      swLng,
      swLat,
      neLng,
      neLat,
      vibeId: onlyOpenMeetups ? f?.vibeId : null,
      onlyMySpots: onlyOpenMeetups ? (f?.onlyMySpots ?? false) : false,
      seatsForMe: onlyOpenMeetups ? (f?.seatsForMe ?? false) : false,
      dateFrom: onlyOpenMeetups ? window?.from : null,
      dateTo: onlyOpenMeetups ? window?.to : null,
      timeOfDay: onlyOpenMeetups ? f?.timeOfDay?.dbValue : null,
      formats: onlyOpenMeetups ? formatTags : null,
      partnerOnly: onlyOpenMeetups ? (f?.partnerOnly ?? false) : false,
      minHostScore: onlyOpenMeetups ? f?.minHostScore : null,
      zeroNoShows: onlyOpenMeetups ? (f?.zeroNoShows ?? false) : false,
    );
  }

  @override
  Future<List<SpotProfileItem>> loadSpotProfiles(int venueId) async {
    final rows = await _repo.db.rpc('spot_profiles', params: {
      'p_venue_id': venueId,
      'p_limit': 20,
    }) as List;
    return rows
        .map((e) => SpotProfileItem.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<SpotDetailData> loadSpotDetail(int venueId) async {
    final results = await Future.wait([
      _repo.venues(),
      _repo.venueSpots(venueId),
      _repo.spotMeetups(venueId),
      _repo.mySpotsSummary(),
    ]);

    final allVenues = results[0] as List<Venue>;
    final venue = allVenues.firstWhere(
      (v) => v.id == venueId,
      orElse: () => Venue(venueId, 'Calicut Spot', 'cafe', 'Calicut'),
    );
    final spots = results[1] as List<VenueSpot>;
    final meetups = results[2] as List<SpotMeetup>;
    final mySpots = results[3] as List<SpotSummary>;
    final matched = mySpots.where((s) => s.venueId == venueId).toList();

    return SpotDetailData(
      venue: venue,
      spots: spots,
      meetups: meetups,
      isFollowing: matched.isNotEmpty,
      alertsOn: matched.isNotEmpty && matched.first.notify,
    );
  }

  @override
  Future<List<SpotSummary>> loadMySpots() => _repo.mySpotsSummary();

  @override
  Future<void> setSpotFollow(int venueId, bool follow, {bool notify = true}) =>
      _repo.followSpot(venueId, follow, notify: notify);

  @override
  Future<void> setSpotAlertPrefs({
    required int venueId,
    required bool notify,
    required String formatPref,
    required List<String> timePrefs,
  }) =>
      _repo.db.rpc('set_spot_alert_prefs', params: {
        'p_venue_id': venueId,
        'p_notify': notify,
        'p_format_pref': formatPref,
        'p_time_prefs': timePrefs,
      });
}

class PreviewDiscoveryRepository implements DiscoveryRepository {
  final Set<int> _followed = {1, 3};
  final Map<int, bool> _alerts = {1: true, 3: true};

  static List<Vibe> get _seedVibes => [
        Vibe(1, 'Coffee meetup', 1, 3, icon: 'coffee'),
        Vibe(2, 'Morning walk', 1, 5, icon: 'walk'),
        Vibe(3, 'Football', 3, 5, icon: 'ball'),
        Vibe(4, 'Sunday brunch', 1, 4, icon: 'brunch'),
        Vibe(5, 'Night drive', 1, 3, icon: 'car'),
        Vibe(6, 'Weekend party', 3, 5, icon: 'party'),
        Vibe(7, 'Board games', 2, 4, icon: 'dice'),
        Vibe(8, 'Beach sunset', 1, 5, icon: 'sunset'),
      ];

  @override
  Future<DiscoverySnapshot> loadExplore(DiscoveryFilterState filters) async {
    final now = DateTime.now();
    final rawMeetups = [
      FeedMeetup.fromMap({
        'meetup_id': 'm-1',
        'vibe': 'Coffee meetup',
        'vibe_id': 1,
        'vibe_icon': 'coffee',
        'venue_id': 3,
        'venue_name': '[Partner cafe], Beach Road',
        'venue_area': 'Beach Road',
        'spot_name': 'Table by the front window',
        'starts_at': now.add(const Duration(hours: 4)).toUtc().toIso8601String(),
        'size_per_gender': 1,
        'men_confirmed': 0,
        'women_confirmed': 1,
        'host_name': 'Neh***',
        'host_age': 25,
        'host_verified': true,
        'host_score': 4.8,
        'distance_m': 1400,
        'seat_open_for_me': true,
        'partner_venue': true,
      }),
      FeedMeetup.fromMap({
        'meetup_id': 'm-2',
        'vibe': 'Morning walk',
        'vibe_id': 2,
        'vibe_icon': 'walk',
        'venue_id': 1,
        'venue_name': 'Calicut Beach, lighthouse end',
        'venue_area': 'Calicut Beach',
        'spot_name': 'Lighthouse gate',
        'starts_at': now.add(const Duration(days: 1, hours: 6)).toUtc().toIso8601String(),
        'size_per_gender': 3,
        'men_confirmed': 1,
        'women_confirmed': 1,
        'host_name': 'Div***',
        'host_age': 27,
        'host_verified': true,
        'host_score': 4.9,
        'distance_m': 2000,
        'seat_open_for_me': true,
        'partner_venue': false,
      }),
      FeedMeetup.fromMap({
        'meetup_id': 'm-3',
        'vibe': 'Football',
        'vibe_id': 3,
        'vibe_icon': 'ball',
        'venue_id': 4,
        'venue_name': '[Partner turf], Mavoor Road',
        'venue_area': 'Mavoor Road',
        'spot_name': 'Turf entrance',
        'starts_at': now.add(const Duration(days: 2, hours: 8)).toUtc().toIso8601String(),
        'size_per_gender': 5,
        'men_confirmed': 3,
        'women_confirmed': 2,
        'host_name': 'Rah***',
        'host_age': 26,
        'host_verified': true,
        'host_score': 4.7,
        'distance_m': 3400,
        'seat_open_for_me': true,
        'partner_venue': true,
      }),
    ];

    final filtered = rawMeetups.where((m) {
      if (filters.vibeId != null && m.vibeId != filters.vibeId) return false;
      if (filters.onlyMySpots && !_followed.contains(m.venueId)) return false;
      if (filters.partnerOnly && !m.partnerVenue) return false;
      if (filters.seatsForMe && !m.seatOpenForMe) return false;
      if (filters.formats.isNotEmpty) {
        final ok = (filters.formats.contains(FormatFilter.oneOnOne) && m.size == 1) ||
            (filters.formats.contains(FormatFilter.smallGroup) &&
                m.size >= 2 &&
                m.size <= 4) ||
            (filters.formats.contains(FormatFilter.bigGroup) && m.size >= 5);
        if (!ok) return false;
      }
      if (m.distanceM > filters.radiusKm * 1000) return false;
      return true;
    }).toList();

    final venues = <MapVenue>[
      for (final vid in filtered.map((e) => e.venueId).toSet())
        () {
          final group = filtered.where((e) => e.venueId == vid).toList();
          final coords = switch (vid) {
            1 => (lat: 11.2560, lng: 75.7690, type: 'beach'),
            3 => (lat: 11.2601, lng: 75.7712, type: 'cafe'),
            4 => (lat: 11.2620, lng: 75.7950, type: 'turf'),
            _ => (lat: 11.2513, lng: 75.7806, type: 'park'),
          };
          return MapVenue.fromMap({
            'venue_id': vid,
            'name': group.first.venueName,
            'type': coords.type,
            'area': group.first.venueArea,
            'partner': group.first.partnerVenue,
            'lat': coords.lat,
            'lng': coords.lng,
            'open_meetups': group.length,
            'vibe_ids': group.map((e) => e.vibeId).toSet().toList(),
            'is_my_spot': _followed.contains(vid),
          });
        }(),
    ];

    return DiscoverySnapshot(
      vibes: _seedVibes,
      venues: venues,
      meetups: filtered,
      allVenues: venues,
    );
  }

  @override
  Future<List<MapVenue>> loadVenuesInBounds({
    required double swLat,
    required double swLng,
    required double neLat,
    required double neLng,
    DiscoveryFilterState? filters,
    bool onlyOpenMeetups = false,
  }) async {
    final snap = await loadExplore(filters ?? const DiscoveryFilterState());
    final source = onlyOpenMeetups ? snap.venues : snap.allVenues;
    return source
        .where(
          (v) =>
              v.lat >= swLat &&
              v.lat <= neLat &&
              v.lng >= swLng &&
              v.lng <= neLng,
        )
        .toList();
  }

  @override
  Future<List<SpotProfileItem>> loadSpotProfiles(int venueId) async => const [
        SpotProfileItem(
          userId: 'spot-u1',
          name: 'Neh***',
          age: 25,
          verified: true,
          hostScore: 4.9,
          homeArea: 'Beach Road',
          sharedVibes: ['Coffee meetup', 'Beach sunset'],
        ),
        SpotProfileItem(
          userId: 'spot-u2',
          name: 'Arj***',
          age: 27,
          verified: true,
          hostScore: 4.7,
          homeArea: 'Mananchira',
          sharedVibes: ['Morning walk', 'Photo walk'],
        ),
      ];

  @override
  Future<SpotDetailData> loadSpotDetail(int venueId) async {
    final now = DateTime.now();
    return SpotDetailData(
      venue: Venue(
        venueId,
        venueId == 1 ? 'Calicut Beach, lighthouse end' : '[Partner cafe], Beach Road',
        venueId == 1 ? 'beach' : 'cafe',
        venueId == 1 ? 'Calicut Beach' : 'Beach Road',
      ),
      spots: [
        VenueSpot(1, venueId, venueId == 1 ? 'Lighthouse gate' : 'Table by the front window'),
        if (venueId == 1) VenueSpot(2, venueId, 'Main beach entrance'),
      ],
      meetups: [
        SpotMeetup.fromMap({
          'meetup_id': 'spot-m-1',
          'vibe': venueId == 1 ? 'Morning walk' : 'Coffee meetup',
          'vibe_icon': venueId == 1 ? 'walk' : 'coffee',
          'spot_name': venueId == 1 ? 'Lighthouse gate' : 'Table by the front window',
          'starts_at': now.add(const Duration(days: 1, hours: 5)).toUtc().toIso8601String(),
          'size_per_gender': 1,
          'men_confirmed': 0,
          'women_confirmed': 1,
          'seat_open_for_me': true,
        }),
      ],
      isFollowing: _followed.contains(venueId),
      alertsOn: _alerts[venueId] ?? false,
    );
  }

  @override
  Future<List<SpotSummary>> loadMySpots() async => [
        for (final vid in _followed)
          SpotSummary.fromMap({
            'venue_id': vid,
            'name': vid == 1
                ? 'Calicut Beach, lighthouse end'
                : '[Partner cafe], Beach Road',
            'type': vid == 1 ? 'beach' : 'cafe',
            'area': vid == 1 ? 'Calicut Beach' : 'Beach Road',
            'notify': _alerts[vid] ?? true,
            'meetups_this_week': vid == 1 ? 4 : 3,
            'label': vid == 1 ? '4 this week' : '3 this week',
          }),
      ];

  @override
  Future<void> setSpotFollow(int venueId, bool follow, {bool notify = true}) async {
    if (follow) {
      _followed.add(venueId);
      _alerts[venueId] = notify;
    } else {
      _followed.remove(venueId);
      _alerts.remove(venueId);
    }
  }

  @override
  Future<void> setSpotAlertPrefs({
    required int venueId,
    required bool notify,
    required String formatPref,
    required List<String> timePrefs,
  }) async {
    _followed.add(venueId);
    _alerts[venueId] = notify;
  }
}

final discoveryRepositoryProvider = Provider<DiscoveryRepository>((ref) {
  final repo = ref.watch(repoProvider);
  if (repo == null) return PreviewDiscoveryRepository();
  return RepoDiscoveryRepository(repo);
});

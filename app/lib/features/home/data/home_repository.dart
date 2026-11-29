import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models.dart';
import '../../../data/repo.dart';
import '../../../services/location_service.dart';
import '../domain/home_models.dart';

abstract class HomeRepository {
  Future<HomeDashboardData> loadDashboard({int? vibeId});
}

class RepoHomeRepository implements HomeRepository {
  RepoHomeRepository(this._repo);

  final CoopleRepo _repo;

  @override
  Future<HomeDashboardData> loadDashboard({int? vibeId}) async {
    final pos = await LocationService.current();
    final results = await Future.wait([
      _repo.homeSummary(),
      _repo.vibeWeekCounts(lat: pos.lat, lng: pos.lng),
      _repo.feed(
        lat: pos.lat,
        lng: pos.lng,
        vibeId: vibeId,
        seatsForMe: true,
        limit: 20,
      ),
      _repo.mySpotsSummary(),
      _repo.requestBox(),
    ]);

    final summary = (results[0] as HomeSummary?) ??
        HomeSummary.fromMap(const <String, dynamic>{});
    final vibeCounts = results[1] as List<VibeWeekCount>;
    final openMeetups = results[2] as List<FeedMeetup>;
    final mySpots = results[3] as List<SpotSummary>;
    final box = results[4] as List<Map<String, dynamic>>;

    final invitesWaiting = box
        .where((e) => e['kind'] == 'invite_received' && e['status'] == 'pending')
        .length;
    final requestsWaiting =
        box.where((e) => e['kind'] == 'request_received').length;
    final depositsWaiting =
        box.where((e) => e['kind'] == 'pay_deposit').length;

    return HomeDashboardData(
      summary: summary,
      vibeCounts: vibeCounts,
      openMeetups: openMeetups,
      mySpots: mySpots,
      invitesWaiting: invitesWaiting,
      requestsWaiting: requestsWaiting,
      depositsWaiting: depositsWaiting,
      readyCheck: const ReadyCheckStatus(
        locationReady: true,
        bluetoothReady: true,
        batteryNote: 'Battery OK',
      ),
    );
  }
}

/// Offline preview data used only when `--dart-define` Supabase keys are omitted.
class PreviewHomeRepository implements HomeRepository {
  @override
  Future<HomeDashboardData> loadDashboard({int? vibeId}) async {
    final allVibes = [
      VibeWeekCount.fromMap({
        'vibe_id': 1,
        'name': 'Coffee meetup',
        'icon': 'coffee',
        'meetups': 6,
        'seats_for_me': 3,
        'label': '6 this week',
      }),
      VibeWeekCount.fromMap({
        'vibe_id': 2,
        'name': 'Morning walk',
        'icon': 'walk',
        'meetups': 4,
        'seats_for_me': 2,
        'label': '4 this week',
      }),
      VibeWeekCount.fromMap({
        'vibe_id': 3,
        'name': 'Football',
        'icon': 'ball',
        'meetups': 2,
        'seats_for_me': 1,
        'label': 'New',
      }),
      VibeWeekCount.fromMap({
        'vibe_id': 4,
        'name': 'Sunday brunch',
        'icon': 'brunch',
        'meetups': 3,
        'seats_for_me': 1,
        'label': '3 this week',
      }),
      VibeWeekCount.fromMap({
        'vibe_id': 8,
        'name': 'Beach sunset',
        'icon': 'sunset',
        'meetups': 2,
        'seats_for_me': 1,
        'label': 'New',
      }),
      VibeWeekCount.fromMap({
        'vibe_id': 7,
        'name': 'Board games',
        'icon': 'dice',
        'meetups': 2,
        'seats_for_me': 1,
        'label': 'New',
      }),
      VibeWeekCount.fromMap({
        'vibe_id': 5,
        'name': 'Night drive',
        'icon': 'car',
        'meetups': 1,
        'seats_for_me': 1,
        'label': 'New',
      }),
      VibeWeekCount.fromMap({
        'vibe_id': 6,
        'name': 'Weekend party',
        'icon': 'party',
        'meetups': 1,
        'seats_for_me': 1,
        'label': 'New',
      }),
    ];

    final now = DateTime.now();
    final meetups = [
      FeedMeetup.fromMap({
        'meetup_id': 'preview-1',
        'vibe': 'Coffee meetup',
        'vibe_id': 1,
        'vibe_icon': 'coffee',
        'venue_id': 3,
        'venue_name': '[Partner cafe], Beach Road',
        'venue_area': 'Beach Road',
        'spot_name': 'Table by the front window',
        'starts_at': now.add(const Duration(hours: 5)).toUtc().toIso8601String(),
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
        'meetup_id': 'preview-2',
        'vibe': 'Morning walk',
        'vibe_id': 2,
        'vibe_icon': 'walk',
        'venue_id': 1,
        'venue_name': 'Calicut Beach, lighthouse end',
        'venue_area': 'Calicut Beach',
        'spot_name': 'Lighthouse gate',
        'starts_at': now.add(const Duration(days: 2)).toUtc().toIso8601String(),
        'size_per_gender': 3,
        'men_confirmed': 2,
        'women_confirmed': 2,
        'host_name': 'Div***',
        'host_age': 26,
        'host_verified': true,
        'host_score': 4.9,
        'distance_m': 2000,
        'seat_open_for_me': true,
        'partner_venue': false,
      }),
    ].where((m) => vibeId == null || m.vibeId == vibeId).toList();

    return HomeDashboardData(
      summary: HomeSummary.fromMap({
        'first_name': 'Rahul',
        'home_area': 'Calicut',
        'meetups_attended': 4,
        'no_shows': 0,
      }),
      vibeCounts: allVibes,
      openMeetups: meetups,
      mySpots: [
        SpotSummary.fromMap({
          'venue_id': 1,
          'name': 'Calicut Beach, lighthouse end',
          'type': 'beach',
          'area': 'Calicut Beach',
          'notify': true,
          'meetups_this_week': 4,
          'label': '4 this week',
        }),
        SpotSummary.fromMap({
          'venue_id': 3,
          'name': '[Partner cafe], Beach Road',
          'type': 'cafe',
          'area': 'Beach Road',
          'notify': true,
          'meetups_this_week': 3,
          'label': '3 this week',
        }),
      ],
      invitesWaiting: 0,
      requestsWaiting: 0,
      depositsWaiting: 0,
      readyCheck: const ReadyCheckStatus(
        locationReady: true,
        bluetoothReady: true,
        batteryNote: 'Battery OK',
      ),
    );
  }
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  final repo = ref.watch(repoProvider);
  if (repo == null) return PreviewHomeRepository();
  return RepoHomeRepository(repo);
});

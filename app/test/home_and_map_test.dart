import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:coople/core/routing/app_router.dart';
import 'package:coople/data/models.dart';
import 'package:coople/features/auth/data/auth_repository.dart';
import 'package:coople/features/home/data/home_repository.dart';
import 'package:coople/features/home/domain/home_models.dart';
import 'package:coople/features/map/data/discovery_repository.dart';
import 'package:coople/features/map/presentation/discovery_controller.dart';
import 'package:coople/main.dart';

class _SignedInAuth implements AuthRepository {
  @override
  bool get isConfigured => true;

  @override
  String? get currentUserId => 'user-123';

  @override
  Stream<String?> get authUserIdChanges => const Stream.empty();

  @override
  Future<void> sendPhoneOtp(String phoneE164) async {}

  @override
  Future<void> verifyPhoneOtp({
    required String phoneE164,
    required String token,
  }) async {}

  @override
  Future<bool> signInWithGoogle() async => true;

  @override
  Future<void> signOut() async {}
}

class _StubHomeRepository implements HomeRepository {
  _StubHomeRepository({required this.nextStartsAt});

  final DateTime? nextStartsAt;

  @override
  Future<HomeDashboardData> loadDashboard({int? vibeId}) async {
    final base = await PreviewHomeRepository().loadDashboard(vibeId: vibeId);
    if (nextStartsAt == null) return base;

    return HomeDashboardData(
      summary: HomeSummary.fromMap({
        'first_name': 'Neha',
        'home_area': 'Nadakkavu',
        'meetups_attended': 5,
        'no_shows': 0,
        'next_meetup_id': 'next-1',
        'next_vibe': 'Coffee meetup',
        'next_vibe_icon': 'coffee',
        'next_venue_name': '[Partner cafe], Beach Road',
        'next_spot_name': 'Table by the front window',
        'next_starts_at': nextStartsAt!.toUtc().toIso8601String(),
        'next_size_per_gender': 1,
        'next_partner_name': 'Rah***',
        'next_partner_age': 27,
        'next_updates_count': 1,
      }),
      vibeCounts: base.vibeCounts,
      openMeetups: base.openMeetups,
      mySpots: base.mySpots,
      invitesWaiting: 2,
      requestsWaiting: 1,
      depositsWaiting: 0,
      readyCheck: const ReadyCheckStatus(
        locationReady: true,
        bluetoothReady: true,
        batteryNote: 'Battery 80%',
      ),
    );
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Home Fresh shows New under 3 and filters seats by vibe',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          homeRepositoryProvider.overrideWithValue(PreviewHomeRepository()),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home_card_fresh')), findsOneWidget);
    expect(find.text('New'), findsWidgets);
    expect(find.text('Seats open for you'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home_vibe_1')));
    await tester.pumpAndSettle();

    expect(find.text('Open meetups you can join'), findsOneWidget);
    expect(find.byKey(const Key('vibe_host_btn')), findsOneWidget);
  });

  testWidgets('Home switches between Booked and DayOf top cards',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          homeRepositoryProvider.overrideWithValue(
            _StubHomeRepository(
              nextStartsAt: DateTime.now().add(const Duration(days: 2)),
            ),
          ),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home_card_booked')), findsOneWidget);
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Needs your answer: 2 invites · 1 request'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          homeRepositoryProvider.overrideWithValue(
            _StubHomeRepository(
              nextStartsAt: DateTime.now().add(const Duration(minutes: 45)),
            ),
          ),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home_card_dayof')), findsOneWidget);
    expect(find.text("I'm heading there"), findsOneWidget);
  });

  testWidgets(
      'MapExplore defaults Seats for me ON, shows venue pins, opens Filters and Spot',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          discoveryRepositoryProvider
              .overrideWithValue(PreviewDiscoveryRepository()),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    expect(container.read(discoveryFilterProvider).seatsForMe, isTrue);

    container.read(appRouterProvider).go('/map');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('map_pin_3')), findsOneWidget);
    await tester.tap(find.byKey(const Key('map_pin_3')));
    await tester.pumpAndSettle();
    expect(find.text('Neh***, 25'), findsOneWidget);
    expect(find.text('Invite to meetup'), findsWidgets);
    expect(find.text('Check-in / View Spot'), findsOneWidget);

    await tester.tap(find.byKey(const Key('map_mode_meetups')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('map_seats_for_me_chip')), findsOneWidget);

    await tester.tap(find.byKey(const Key('map_pin_3')));
    await tester.pumpAndSettle();
    expect(find.text('Open spot'), findsOneWidget);

    await tester.tap(find.text('Open spot'));
    await tester.pumpAndSettle();
    expect(find.text('MEETING SPOTS HERE'), findsOneWidget);
    expect(find.text('Host a meetup here'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:coople/core/routing/app_router.dart';
import 'package:coople/features/auth/data/auth_repository.dart';
import 'package:coople/features/meetup/data/meetup_repository.dart';
import 'package:coople/features/venue/data/venue_repository.dart';
import 'package:coople/main.dart';
import 'package:coople/services/location_service.dart';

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

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    LocationService.debugOverride = calicut;
  });

  tearDownAll(() {
    LocationService.debugOverride = null;
  });

  testWidgets('1+1 day-of -> Tap & Talk -> Connect -> match & coupon',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final venueRepo = PreviewVenueRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          meetupRepositoryProvider.overrideWithValue(PreviewMeetupRepository()),
          venueRepositoryProvider.overrideWithValue(venueRepo),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    container.read(appRouterProvider).go('/meetup/m-open-1/taptalk');
    await tester.pumpAndSettle();

    expect(find.text('Find each other'), findsOneWidget);
    expect(find.byKey(const Key('weve_met_btn')), findsOneWidget);

    await tester.tap(find.byKey(const Key('weve_met_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Enjoy the conversation'), findsOneWidget);
    await tester.tap(find.text('Continue to Connect or Pass'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('one_connect_btn')), findsOneWidget);
    await tester.tap(find.byKey(const Key('one_connect_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Choice saved'), findsOneWidget);
    await tester.tap(find.byKey(const Key('check_results_btn')));
    await tester.pumpAndSettle();

    expect(find.text("It's a Coople"), findsOneWidget);
    expect(find.text('COOP-7K2N9A'), findsOneWidget);
  });

  testWidgets('Group timer -> Pick -> Group results flow works cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final venueRepo = PreviewVenueRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          meetupRepositoryProvider.overrideWithValue(PreviewMeetupRepository()),
          venueRepositoryProvider.overrideWithValue(venueRepo),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    container.read(appRouterProvider).go('/meetup/m-grp-1/timer');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Talk timer'), findsOneWidget);
    expect(find.text('Checked in'), findsOneWidget);
    await tester.tap(find.text('Connect or Pass'));
    await tester.pumpAndSettle();

    expect(find.text('Connect or Pass'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pick_member_u-host')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('save_choices_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Your results'), findsOneWidget);
    expect(find.text("It's a Coople"), findsOneWidget);
    expect(find.textContaining('COOP-7K2N9A'), findsOneWidget);
  });
}

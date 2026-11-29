import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:coople/core/routing/app_router.dart';
import 'package:coople/features/auth/data/auth_repository.dart';
import 'package:coople/features/onboarding/data/onboarding_repository.dart';
import 'package:coople/features/onboarding/domain/onboarding_models.dart';
import 'package:coople/features/onboarding/presentation/onboarding_controller.dart';
import 'package:coople/main.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.uid});

  String? uid;
  final List<String> sentPhones = [];
  String? verifiedPhone;
  String? verifiedCode;
  final _ctrl = StreamController<String?>.broadcast();

  @override
  bool get isConfigured => true;

  @override
  String? get currentUserId => uid;

  @override
  Stream<String?> get authUserIdChanges => _ctrl.stream;

  @override
  Future<void> sendPhoneOtp(String phoneE164) async {
    sentPhones.add(phoneE164);
  }

  @override
  Future<void> verifyPhoneOtp({
    required String phoneE164,
    required String token,
  }) async {
    verifiedPhone = phoneE164;
    verifiedCode = token;
    uid = 'user-123';
  }

  @override
  Future<bool> signInWithGoogle() async {
    uid = 'google-user-123';
    _ctrl.add(uid);
    return true;
  }

  @override
  Future<void> signOut() async {
    uid = null;
  }
}

class _FakeOnboardingRepository implements OnboardingRepository {
  OnboardingSubmission? lastSubmission;

  @override
  Future<OnboardingCatalog> fetchCatalog() async =>
      OnboardingCatalog.offlineSeed();

  @override
  Future<bool> hasProfile() async => lastSubmission != null;

  @override
  Future<void> saveOnboarding(OnboardingSubmission submission) async {
    lastSubmission = submission;
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Phone OTP login normalizes Indian number and navigates to basics',
      (tester) async {
    final authRepo = _FakeAuthRepository();
    final onbRepo = _FakeOnboardingRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepo),
          onboardingRepositoryProvider.overrideWithValue(onbRepo),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Meet Your Coople'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('phone_input')), '9876543210');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();

    expect(authRepo.sentPhones, ['+919876543210']);
    expect(find.text('Enter the code'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('otp_input')), '123456');
    await tester.tap(find.text('Verify & continue'));
    await tester.pumpAndSettle();

    expect(authRepo.verifiedPhone, '+919876543210');
    expect(authRepo.verifiedCode, '123456');
    expect(find.text('The basics'), findsOneWidget);
  });

  testWidgets('OnbBasics validates name and DOB before advancing to OnbVibes',
      (tester) async {
    final authRepo = _FakeAuthRepository(uid: 'user-123');
    final onbRepo = _FakeOnboardingRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepo),
          onboardingRepositoryProvider.overrideWithValue(onbRepo),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    container.read(appRouterProvider).go('/onboarding/basics');
    await tester.pumpAndSettle();

    expect(find.text('The basics'), findsOneWidget);
    expect(
      find.text(
        'Shown as Neh*** until you both connect. Your number is never shown.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a first name (2–30 letters, spaces or hyphens only).'),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const Key('basics_first_name')), 'Neha');
    container
        .read(onboardingControllerProvider.notifier)
        .setDob(DateTime(2001, 3, 14));

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Your vibes'), findsOneWidget);
  });

  testWidgets('OnbVibes requires 5 vibes and OnbSpots saves full onboarding',
      (tester) async {
    final authRepo = _FakeAuthRepository(uid: 'user-123');
    final onbRepo = _FakeOnboardingRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepo),
          onboardingRepositoryProvider.overrideWithValue(onbRepo),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    container.read(appRouterProvider).go('/onboarding/basics');
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('basics_first_name')), 'Neha');
    container
        .read(onboardingControllerProvider.notifier)
        .setDob(DateTime(2001, 3, 14));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('0 of 5 picked'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text('Pick at least 5 vibes so we can match meetups to you.'),
      findsOneWidget,
    );

    for (var id = 1; id <= 5; id++) {
      await tester.tap(find.byKey(Key('vibe_$id')));
    }
    await tester.pumpAndSettle();
    expect(find.text('5 picked'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Favourite spots'), findsOneWidget);

    await tester.tap(find.byKey(const Key('spot_add_1')));
    await tester.tap(find.byKey(const Key('spot_add_3')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue to verification'));
    await tester.pumpAndSettle();

    expect(onbRepo.lastSubmission, isNotNull);
    expect(onbRepo.lastSubmission!.firstName, 'Neha');
    expect(onbRepo.lastSubmission!.vibeIds, [1, 2, 3, 4, 5]);
    expect(onbRepo.lastSubmission!.spotAlerts.keys.toSet(), {1, 3});
    expect(find.text("Verify it's really you"), findsOneWidget);
  });

  testWidgets('Google Sign-In authenticates and advances to basics',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final auth = _FakeAuthRepository();
    final onbRepo = _FakeOnboardingRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          onboardingRepositoryProvider.overrideWithValue(onbRepo),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('google_signin_btn')), findsOneWidget);
    await tester.tap(find.byKey(const Key('google_signin_btn')));
    await tester.pumpAndSettle();

    expect(auth.currentUserId, 'google-user-123');
    expect(find.text('The basics'), findsOneWidget);
  });

  testWidgets('OAuth deep-link callback routes cleanly without GoException',
      (tester) async {
    final auth = _FakeAuthRepository();
    final onbRepo = _FakeOnboardingRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          onboardingRepositoryProvider.overrideWithValue(onbRepo),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    container.read(appRouterProvider).go('com.coople.app://login-callback/?code=test-123');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Signing you in…'), findsOneWidget);

    await auth.signInWithGoogle();
    await tester.pumpAndSettle();
    expect(find.text('The basics'), findsOneWidget);
  });
}

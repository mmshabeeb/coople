import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:coople/core/routing/app_router.dart';
import 'package:coople/features/auth/data/auth_repository.dart';
import 'package:coople/features/post/data/post_repository.dart';
import 'package:coople/features/safety/data/safety_repository.dart';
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

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Chat screen displays match header, coupon, and sends message',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final postRepo = PreviewPostRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          postRepositoryProvider.overrideWithValue(postRepo),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    container.read(appRouterProvider).go('/chat/match-1');
    await tester.pumpAndSettle();

    expect(find.text('Rahul, 29'), findsOneWidget);
    expect(find.text("It's a Coople"), findsOneWidget);
    expect(find.textContaining('COOP-7K2N9A'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('chat_input')),
      'See you at 6 AM!',
    );
    await tester.tap(find.byKey(const Key('chat_send_btn')));
    await tester.pumpAndSettle();

    expect(find.text('See you at 6 AM!'), findsOneWidget);
  });

  testWidgets('MyMeetups tabs filter correctly and Profile switches preview modes',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          postRepositoryProvider.overrideWithValue(PreviewPostRepository()),
          safetyRepositoryProvider.overrideWithValue(PreviewSafetyRepository()),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    container.read(appRouterProvider).go('/meetups');
    await tester.pumpAndSettle();

    expect(find.text('My meetups'), findsOneWidget);
    expect(find.text('Pay deposit'), findsOneWidget);

    await tester.tap(find.byKey(const Key('meetups_tab_hosting')));
    await tester.pumpAndSettle();
    expect(find.textContaining('BOARD GAMES'), findsOneWidget);

    await tester.tap(find.byKey(const Key('meetups_tab_past')));
    await tester.pumpAndSettle();
    expect(find.text('1 Coople'), findsOneWidget);

    container.read(appRouterProvider).go('/profile');
    await tester.pumpAndSettle();
    expect(find.text('Neha, 25'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile_view_beforeMeeting')));
    await tester.pumpAndSettle();
    expect(find.text('Neh***, 25'), findsOneWidget);

    container.read(appRouterProvider).go('/safety');
    await tester.pumpAndSettle();
    expect(find.text('Safety centre'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('test_sos_btn')),
      250,
    );
    await tester.tap(find.byKey(const Key('test_sos_btn')));
    await tester.pumpAndSettle();
    expect(
      find.text('Test SOS ran cleanly. Your trusted contact was NOT alerted.'),
      findsOneWidget,
    );
  });
}

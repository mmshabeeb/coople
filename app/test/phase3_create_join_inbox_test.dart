import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:coople/core/routing/app_router.dart';
import 'package:coople/features/auth/data/auth_repository.dart';
import 'package:coople/features/meetup/data/meetup_repository.dart';
import 'package:coople/features/trust/data/trust_repository.dart';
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

  testWidgets('CreatePick -> OneCreate -> HostDashboard -> OneFind flow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = PreviewMeetupRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          meetupRepositoryProvider.overrideWithValue(repo),
          trustRepositoryProvider.overrideWithValue(
            PreviewTrustRepository(verified: true),
          ),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    container.read(appRouterProvider).go('/create');
    await tester.pumpAndSettle();

    expect(find.text('1+1 private'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pick_one_on_one')));
    await tester.pumpAndSettle();

    expect(find.text('Plan a 1+1 meetup'), findsOneWidget);
    await tester.tap(find.text('Publish Coffee meetup 1+1'));
    await tester.pumpAndSettle();

    expect(find.text('Pick who joins you'), findsOneWidget);
    await tester.tap(find.byKey(const Key('host_find_coople_card')));
    await tester.pumpAndSettle();

    expect(find.text('Find your Coople'), findsOneWidget);
    expect(find.text('Not available'), findsOneWidget);
  });

  testWidgets('GrpCreate respects 5+5 launch cap from app_settings',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = PreviewMeetupRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          meetupRepositoryProvider.overrideWithValue(repo),
          trustRepositoryProvider.overrideWithValue(
            PreviewTrustRepository(verified: true),
          ),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    container.read(appRouterProvider).go('/create/group');
    await tester.pumpAndSettle();

    expect(find.text('3 + 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('grp_pick_vibe_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning walk'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('picker_vibe_confirm_btn')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('grp_size_inc')));
    await tester.tap(find.byKey(const Key('grp_size_inc')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('grp_size_inc')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('grp_size_inc')));
    await tester.pumpAndSettle();

    expect(find.text('5 + 5'), findsOneWidget);
    expect(find.text('6 + 6'), findsNothing);
  });

  testWidgets('Inbox shows tabs & Not available, Safety toggles Open to invites',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = PreviewMeetupRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          meetupRepositoryProvider.overrideWithValue(repo),
          trustRepositoryProvider.overrideWithValue(
            PreviewTrustRepository(verified: true),
          ),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    container.read(appRouterProvider).go('/inbox');
    await tester.pumpAndSettle();

    expect(find.text('Request box'), findsOneWidget);
    expect(find.text('Neh***, 25 invited you'), findsOneWidget);

    await tester.tap(find.byKey(const Key('inbox_tab_2')));
    await tester.pumpAndSettle();
    expect(find.text('Not available'), findsOneWidget);

    container.read(appRouterProvider).go('/safety');
    await tester.pumpAndSettle();

    expect(await repo.getOpenToInvites(), isFalse);
    await tester.tap(find.byKey(const Key('safety_open_to_invites_switch')));
    await tester.pumpAndSettle();
    expect(await repo.getOpenToInvites(), isTrue);
  });
}

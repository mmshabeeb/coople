import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:coople/core/routing/app_router.dart';
import 'package:coople/features/auth/data/auth_repository.dart';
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

  testWidgets('Verify screen runs KYC check and uploads private photos',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final trustRepo = PreviewTrustRepository();
    await trustRepo.uploadPhoto(bytes: Uint8List.fromList([1, 2, 3]), position: 1);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_SignedInAuth()),
          trustRepositoryProvider.overrideWithValue(trustRepo),
        ],
        child: const CoopleApp(),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoopleApp)),
    );
    container.read(appRouterProvider).go('/verify');
    await tester.pumpAndSettle();

    expect(find.text("Verify it's really you"), findsOneWidget);
    expect(find.text('Photo 1'), findsOneWidget);
    expect(find.text('Start selfie check'), findsOneWidget);

    await tester.tap(find.byKey(const Key('verify_primary_btn')));
    await tester.pumpAndSettle();

    expect(await trustRepo.isVerified(), isTrue);
    expect(find.text('Go to Home'), findsOneWidget);
  });
}

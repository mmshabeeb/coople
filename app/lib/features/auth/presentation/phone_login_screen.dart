import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_icons.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../onboarding/data/onboarding_repository.dart';
import '../data/auth_repository.dart';
import 'auth_controller.dart';

class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  StreamSubscription<String?>? _authSub;
  bool _navigatedAfterLogin = false;

  @override
  void initState() {
    super.initState();
    _authSub = ref.read(authRepositoryProvider).authUserIdChanges.listen((uid) {
      if (uid != null && mounted && !_navigatedAfterLogin) {
        _routeAfterSignIn();
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _routeAfterSignIn() async {
    if (_navigatedAfterLogin) return;
    _navigatedAfterLogin = true;
    try {
      final hasProfile = await ref.read(onboardingRepositoryProvider).hasProfile();
      if (!mounted) return;
      context.go(hasProfile ? '/home' : '/onboarding/basics');
    } catch (_) {
      if (!mounted) return;
      context.go('/onboarding/basics');
    }
  }

  Future<void> _onGoogleSignIn() async {
    final ok =
        await ref.read(phoneAuthControllerProvider.notifier).signInWithGoogle();
    if (ok &&
        mounted &&
        ref.read(authRepositoryProvider).currentUserId != null) {
      await _routeAfterSignIn();
    }
  }

  Future<void> _onSendOtp() async {
    await ref
        .read(phoneAuthControllerProvider.notifier)
        .sendOtp(_phoneController.text);
  }

  Future<void> _onVerifyOtp() async {
    final ok = await ref
        .read(phoneAuthControllerProvider.notifier)
        .verifyOtp(_otpController.text);
    if (ok && mounted) {
      await _routeAfterSignIn();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(phoneAuthControllerProvider);
    final isConfigured = ref.watch(authRepositoryProvider).isConfigured;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CoopleProgressBars(activeStep: 1),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const CoopleWordmark(height: 26),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: CoopleColors.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: CoopleColors.border),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CoopleIcon(
                                svgPath: CoopleSvgPaths.pin,
                                size: 13,
                                color: CoopleColors.peach,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Calicut',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CoopleColors.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const CoopleBrandBanner(height: 112),
                    const SizedBox(height: 16),
                    const Text(
                      'Step 1 of 8',
                      style: TextStyle(fontSize: 12, color: CoopleColors.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      authState.otpSent
                          ? 'Enter the code'
                          : 'Meet Your Coople',
                      style: theme.textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      authState.otpSent
                          ? 'Sent by SMS to ${authState.phoneInput}.'
                          : 'No swiping. Meet in person first at approved spots with equal men and women.',
                      style: const TextStyle(
                        fontSize: 14,
                        color: CoopleColors.subtext,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (!isConfigured) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: CoopleColors.surfaceLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: CoopleColors.peach),
                        ),
                        child: const Text(
                          'Supabase keys not provided. Run with --dart-define=SUPABASE_URL=... '
                          'and --dart-define=SUPABASE_ANON_KEY=... to enable live OTP sign-in.',
                          style: TextStyle(
                            fontSize: 12,
                            color: CoopleColors.peach,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (!authState.otpSent) ...[
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          key: const Key('google_signin_btn'),
                          onPressed: authState.loading ? null : _onGoogleSignIn,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CoopleColors.text,
                            foregroundColor: CoopleColors.bg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          icon: const Text(
                            'G',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: CoopleColors.bg,
                            ),
                          ),
                          label: const Text(
                            'Continue with Google',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Expanded(child: Divider(color: CoopleColors.border)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'OR MOBILE OTP',
                              style: TextStyle(
                                fontSize: 11,
                                color: CoopleColors.muted,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: CoopleColors.border)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'MOBILE NUMBER',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CoopleColors.muted,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        key: const Key('phone_input'),
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        onChanged: (_) => ref
                            .read(phoneAuthControllerProvider.notifier)
                            .clearError(),
                        style: const TextStyle(
                          fontSize: 16,
                          color: CoopleColors.text,
                        ),
                        decoration: const InputDecoration(
                          hintText: '+91 98765 43210',
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(12),
                            child: CoopleIcon(
                              svgPath: CoopleSvgPaths.phone,
                              size: 18,
                              color: CoopleColors.peach,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Your phone number is used only for login and is never shown to anyone.',
                        style: TextStyle(
                          fontSize: 12,
                          color: CoopleColors.muted,
                          height: 1.4,
                        ),
                      ),
                    ] else ...[
                      const Text(
                        '6-DIGIT OTP',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CoopleColors.muted,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        key: const Key('otp_input'),
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        onChanged: (_) => ref
                            .read(phoneAuthControllerProvider.notifier)
                            .clearError(),
                        style: const TextStyle(
                          fontSize: 20,
                          letterSpacing: 6,
                          fontWeight: FontWeight.w600,
                          color: CoopleColors.text,
                        ),
                        decoration: const InputDecoration(
                          counterText: '',
                          hintText: '••••••',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          TextButton(
                            onPressed: authState.loading
                                ? null
                                : () {
                                    _otpController.clear();
                                    ref
                                        .read(
                                          phoneAuthControllerProvider.notifier,
                                        )
                                        .editNumber();
                                  },
                            style: TextButton.styleFrom(
                              minimumSize: const Size(44, 44),
                              foregroundColor: CoopleColors.peach,
                            ),
                            child: const Text('Change number'),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: authState.loading ? null : _onSendOtp,
                            style: TextButton.styleFrom(
                              minimumSize: const Size(44, 44),
                              foregroundColor: CoopleColors.muted,
                            ),
                            child: const Text('Resend code'),
                          ),
                        ],
                      ),
                    ],
                    if (authState.error != null) ...[
                      const SizedBox(height: 12),
                      CoopleErrorBanner(message: authState.error!),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isConfigured) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => context.go('/onboarding/basics'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: CoopleColors.text,
                          side: const BorderSide(color: CoopleColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Preview onboarding UI (offline)'),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  CooplePrimaryButton(
                    label: authState.otpSent ? 'Verify & continue' : 'Send OTP',
                    loading: authState.loading,
                    onPressed: authState.otpSent ? _onVerifyOtp : _onSendOtp,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

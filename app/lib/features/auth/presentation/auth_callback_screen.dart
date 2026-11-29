import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/coople_theme.dart';
import '../../onboarding/data/onboarding_repository.dart';
import '../data/auth_repository.dart';

/// Handles Supabase OAuth deep-link redirects (`com.coople.app://login-callback/?code=...`)
/// while `supabase_flutter` finishes exchanging the PKCE auth code for a session.
class AuthCallbackScreen extends ConsumerStatefulWidget {
  const AuthCallbackScreen({super.key});

  @override
  ConsumerState<AuthCallbackScreen> createState() => _AuthCallbackScreenState();
}

class _AuthCallbackScreenState extends ConsumerState<AuthCallbackScreen> {
  StreamSubscription<String?>? _sub;
  Timer? _fallback;
  bool _routed = false;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authRepositoryProvider);
    if (auth.currentUserId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _goNext());
    } else {
      _sub = auth.authUserIdChanges.listen((uid) {
        if (uid != null) _goNext();
      });
      _fallback = Timer(const Duration(seconds: 12), () {
        if (mounted && !_routed) {
          context.go('/login');
        }
      });
    }
  }

  Future<void> _goNext() async {
    if (_routed || !mounted) return;
    _routed = true;
    _fallback?.cancel();
    try {
      final hasProfile =
          await ref.read(onboardingRepositoryProvider).hasProfile();
      if (!mounted) return;
      context.go(hasProfile ? '/home' : '/onboarding/basics');
    } catch (_) {
      if (!mounted) return;
      context.go('/onboarding/basics');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _fallback?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: CoopleColors.pink),
            SizedBox(height: 16),
            Text(
              'Signing you in…',
              style: TextStyle(fontSize: 14, color: CoopleColors.subtext),
            ),
          ],
        ),
      ),
    );
  }
}

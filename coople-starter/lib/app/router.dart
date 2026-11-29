import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/repo.dart';
import '../features/auth/login_screen.dart';
import '../features/feed/feed_screen.dart';
import '../features/live/tap_talk_screen.dart';
import '../features/map/map_screen.dart';
import '../features/meetup/meetup_screen.dart';
import '../features/onboarding/onboarding_screen.dart';

/// Re-runs the redirect whenever the user signs in or out.
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh() {
    _sub = Supabase.instance.client.auth.onAuthStateChange.listen((_) => notifyListeners());
  }
  late final StreamSubscription _sub;
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final repo = ref.read(repoProvider);
  final refresh = _AuthRefresh();
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) async {
      final loggingIn = state.matchedLocation == '/login';
      if (repo.uid == null) return loggingIn ? null : '/login';
      final onboarding = state.matchedLocation == '/onboarding';
      final profile = await repo.myProfile();
      if (profile == null) return onboarding ? null : '/onboarding';
      if (loggingIn || onboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/', builder: (_, __) => const FeedScreen()),
      GoRoute(path: '/map', builder: (_, __) => const MapScreen()),
      GoRoute(path: '/meetup/:id', builder: (_, s) => MeetupScreen(meetupId: s.pathParameters['id']!)),
      GoRoute(path: '/meetup/:id/live', builder: (_, s) => TapTalkScreen(meetupId: s.pathParameters['id']!)),
    ],
  );
});

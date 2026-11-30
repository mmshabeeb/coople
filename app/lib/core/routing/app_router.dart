import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/auth_callback_screen.dart';
import '../../features/auth/presentation/phone_login_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/vibe_meetups_screen.dart';
import '../../features/inbox/presentation/inbox_screen.dart';
import '../../features/map/presentation/map_alerts_screen.dart';
import '../../features/map/presentation/map_explore_screen.dart';
import '../../features/map/presentation/map_filters_screen.dart';
import '../../features/map/presentation/map_spot_screen.dart';
import '../../features/meetup/presentation/create_pick_screen.dart';
import '../../features/meetup/presentation/grp_create_screen.dart';
import '../../features/meetup/presentation/host_dashboard_screen.dart';
import '../../features/meetup/presentation/meetup_join_screen.dart';
import '../../features/meetup/presentation/one_create_screen.dart';
import '../../features/meetup/presentation/one_find_screen.dart';
import '../../features/onboarding/presentation/onb_basics_screen.dart';
import '../../features/onboarding/presentation/onb_spots_screen.dart';
import '../../features/onboarding/presentation/onb_vibes_screen.dart';
import '../../features/onboarding/presentation/verify_pending_screen.dart';
import '../../features/post/presentation/chat_screen.dart';
import '../../features/post/presentation/my_meetups_screen.dart';
import '../../features/post/presentation/profile_screen.dart';
import '../../features/safety/presentation/safety_screen.dart';
import '../../features/trust/presentation/selfie_verification_screen.dart';
import '../../features/venue/presentation/grp_results_screen.dart';
import '../../features/venue/presentation/grp_timer_screen.dart';
import '../../features/venue/presentation/one_day_of_screen.dart';
import '../../features/venue/presentation/pick_screen.dart';
import '../../features/venue/presentation/tap_talk_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  final initialRoute = authRepo.currentUserId == null ? '/login' : '/home';

  return GoRouter(
    initialLocation: initialRoute,
    redirect: (_, state) {
      if (state.uri.scheme == 'com.coople.app' ||
          state.uri.host == 'login-callback' ||
          state.uri.path == '/login-callback') {
        return '/auth/callback';
      }
      return null;
    },
    onException: (_, state, router) {
      if (state.uri.scheme == 'com.coople.app' ||
          state.uri.host == 'login-callback' ||
          state.uri.queryParameters.containsKey('code')) {
        router.go('/auth/callback');
        return;
      }
      router.go(authRepo.currentUserId == null ? '/login' : '/home');
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => const PhoneLoginScreen(),
      ),
      GoRoute(
        path: '/auth/callback',
        builder: (_, _) => const AuthCallbackScreen(),
      ),
      GoRoute(
        path: '/login-callback',
        builder: (_, _) => const AuthCallbackScreen(),
      ),
      GoRoute(
        path: '/onboarding/basics',
        builder: (_, _) => const OnbBasicsScreen(),
      ),
      GoRoute(
        path: '/onboarding/vibes',
        builder: (_, _) => const OnbVibesScreen(),
      ),
      GoRoute(
        path: '/onboarding/spots',
        builder: (_, _) => const OnbSpotsScreen(),
      ),
      GoRoute(
        path: '/verify',
        builder: (_, _) => const VerifyPendingScreen(),
      ),
      GoRoute(
        path: '/verify/selfie',
        builder: (_, _) => const SelfieVerificationScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, _) => const HomeScreen(),
      ),
      GoRoute(
        path: '/vibe/:vibeId',
        builder: (_, state) {
          final id = int.tryParse(state.pathParameters['vibeId'] ?? '') ?? 1;
          return VibeMeetupsScreen(vibeId: id);
        },
      ),
      GoRoute(
        path: '/map',
        builder: (_, _) => const MapExploreScreen(),
      ),
      GoRoute(
        path: '/map/filters',
        builder: (_, _) => const MapFiltersScreen(),
      ),
      GoRoute(
        path: '/map/spot/:venueId',
        builder: (_, state) {
          final id = int.tryParse(state.pathParameters['venueId'] ?? '') ?? 1;
          return MapSpotScreen(venueId: id);
        },
      ),
      GoRoute(
        path: '/map/alerts',
        builder: (_, _) => const MapAlertsScreen(),
      ),
      GoRoute(
        path: '/create',
        builder: (_, _) => const CreatePickScreen(),
      ),
      GoRoute(
        path: '/create/one',
        builder: (_, state) {
          final vid = int.tryParse(state.uri.queryParameters['venueId'] ?? '');
          return OneCreateScreen(initialVenueId: vid);
        },
      ),
      GoRoute(
        path: '/create/group',
        builder: (_, _) => const GrpCreateScreen(),
      ),
      GoRoute(
        path: '/meetup/:meetupId',
        builder: (_, state) => MeetupJoinScreen(
          meetupId: state.pathParameters['meetupId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/meetup/:meetupId/host',
        builder: (_, state) => HostDashboardScreen(
          meetupId: state.pathParameters['meetupId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/meetup/:meetupId/find',
        builder: (_, state) => OneFindScreen(
          meetupId: state.pathParameters['meetupId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/meetup/:meetupId/dayof',
        builder: (_, state) => OneDayOfScreen(
          meetupId: state.pathParameters['meetupId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/meetup/:meetupId/taptalk',
        builder: (_, state) => TapTalkScreen(
          meetupId: state.pathParameters['meetupId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/meetup/:meetupId/timer',
        builder: (_, state) => GrpTimerScreen(
          meetupId: state.pathParameters['meetupId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/meetup/:meetupId/pick',
        builder: (_, state) => PickScreen(
          meetupId: state.pathParameters['meetupId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/meetup/:meetupId/results',
        builder: (_, state) => GrpResultsScreen(
          meetupId: state.pathParameters['meetupId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/inbox',
        builder: (_, _) => const InboxScreen(),
      ),
      GoRoute(
        path: '/safety',
        builder: (_, _) => const SafetyScreen(),
      ),
      GoRoute(
        path: '/chat/:matchId',
        builder: (_, state) => ChatScreen(
          matchId: state.pathParameters['matchId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/meetups',
        builder: (_, _) => const MyMeetupsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, _) => const ProfileScreen(),
      ),
    ],
  );
});

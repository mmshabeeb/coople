import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'ui/core/theme/coople_theme.dart';
import 'domain/models/encounter_state.dart';
import 'ui/features/encounter/view_models/encounter_view_model.dart';
import 'ui/features/navigation/views/main_navigation_shell.dart';
import 'ui/features/home/view_models/meets_view_model.dart';
import 'ui/features/home/views/home_screen.dart';
import 'ui/features/encounter/views/onboarding_screen.dart';
import 'ui/features/encounter/views/intent_screen.dart';
import 'ui/features/encounter/views/geofence_arrival_screen.dart';
import 'ui/features/encounter/views/ble_handshake_screen.dart';
import 'ui/features/encounter/views/lockout_buffer_screen.dart';
import 'ui/features/encounter/views/double_blind_screen.dart';
import 'ui/features/encounter/views/chat_unlocked_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CoopleApp());
}

class CoopleApp extends StatelessWidget {
  const CoopleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EncounterViewModel()),
        ChangeNotifierProvider(create: (_) => MeetsViewModel()),
      ],
      child: MaterialApp(
        title: 'Coople — Meet First, Match Later',
        debugShowCheckedModeBanner: false,
        theme: CoopleTheme.darkTheme,
        home: const MainStageRouter(),
      ),
    );
  }
}

class MainStageRouter extends StatelessWidget {
  const MainStageRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EncounterViewModel>();

    switch (vm.stage) {
      case EncounterStage.home:
        return const MainNavigationShell();
      case EncounterStage.onboarding:
        return const OnboardingScreen();
      case EncounterStage.intent:
        return const IntentScreen();
      case EncounterStage.arrived:
        return const GeofenceArrivalScreen();
      case EncounterStage.proximity:
        return const BleHandshakeScreen();
      case EncounterStage.lockout:
        return const LockoutBufferScreen();
      case EncounterStage.rating:
        return const DoubleBlindScreen();
      case EncounterStage.resolved:
      case EncounterStage.chat:
        return const ChatUnlockedScreen();
    }
  }
}

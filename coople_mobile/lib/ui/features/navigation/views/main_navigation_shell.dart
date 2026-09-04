import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/coople_theme.dart';
import '../../encounter/view_models/encounter_view_model.dart';
import '../../home/view_models/meets_view_model.dart';
import '../../home/views/home_screen.dart';
import '../../spots/views/spots_screen.dart';
import '../../chats/views/chats_screen.dart';
import '../../profile/views/profile_screen.dart';
import '../../encounter/views/geofence_arrival_screen.dart';
import '../../encounter/views/ble_handshake_screen.dart';
import '../../encounter/views/lockout_buffer_screen.dart';
import '../../encounter/views/double_blind_screen.dart';
import '../../encounter/views/chat_unlocked_screen.dart';
import '../../../../domain/models/encounter_state.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final encounterVm = context.watch<EncounterViewModel>();
    final meetsVm = context.watch<MeetsViewModel>();

    // If an encounter is actively in progress beyond home/onboarding/intent,
    // we can either show it inside the Encounter tab or full screen.
    final bool isEncounterActive = encounterVm.stage == EncounterStage.arrived ||
        encounterVm.stage == EncounterStage.proximity ||
        encounterVm.stage == EncounterStage.lockout ||
        encounterVm.stage == EncounterStage.rating;

    final List<Widget> pages = [
      // Tab 0: Meets Feed
      HomeScreen(
        onStartPhysicalEncounter: () {
          encounterVm.setStage(EncounterStage.arrived);
          setState(() => _currentIndex = 2); // Switch to Encounter tab
        },
      ),

      // Tab 1: Spots
      const SpotsScreen(),

      // Tab 2: Encounter / Radar
      _buildEncounterTab(encounterVm),

      // Tab 3: Chats
      encounterVm.stage == EncounterStage.chat
          ? const ChatUnlockedScreen()
          : const ChatsScreen(),

      // Tab 4: Profile
      ProfileScreen(viewModel: meetsVm),
    ];

    return Scaffold(
      backgroundColor: CoopleTheme.bgDark,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),

      // Custom Modern Bottom Navigation Bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16, top: 4),
        decoration: BoxDecoration(
          color: Colors.transparent,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            color: const Color(0xFF140B24).withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(36),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: CoopleTheme.purple.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.explore_rounded,
                label: 'Meets',
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.storefront_rounded,
                label: 'Spots',
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.radar_rounded,
                label: 'Radar',
                hasActiveDot: isEncounterActive,
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.chat_bubble_rounded,
                label: 'Chats',
                badgeText: '1',
              ),
              _buildNavItem(
                index: 4,
                icon: Icons.person_rounded,
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    bool hasActiveDot = false,
    String? badgeText,
  }) {
    final isSelected = _currentIndex == index;

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? CoopleTheme.pink.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isSelected ? CoopleTheme.pink : Colors.white60,
                ),
                if (hasActiveDot)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                if (badgeText != null && !isSelected)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: CoopleTheme.pink,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      child: Text(
                        badgeText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: CoopleTheme.pink,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEncounterTab(EncounterViewModel vm) {
    switch (vm.stage) {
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
      default:
        // When idle, shows encounter radar launcher
        return const GeofenceArrivalScreen();
    }
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../ui/core/theme/coople_theme.dart';
import '../view_models/encounter_view_model.dart';

class GeofenceArrivalScreen extends StatelessWidget {
  const GeofenceArrivalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EncounterViewModel>();
    final venueName = vm.activeMeet != null ? vm.activeMeet!.location : vm.selectedVenue.name;
    final meetTitle = vm.activeMeet?.title ?? 'Scheduled Encounter';
    final meetFormat = vm.activeMeet?.formatLabel ?? '1 on 1 Meet';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 22),
          onPressed: () => vm.goToHome(),
          tooltip: 'Return to Meets',
        ),
        title: Image.asset('assets/images/coople_logo.png', height: 26),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 20),
            onPressed: () => vm.resetEncounter(),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),

              // Animated Map Pin Icon
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: CoopleTheme.cyan.withOpacity(0.12),
                  border: Border.all(color: CoopleTheme.cyan.withOpacity(0.4), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: CoopleTheme.cyan.withOpacity(0.2),
                      blurRadius: 30,
                      spreadRadius: 6,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.location_on_rounded, size: 44, color: CoopleTheme.cyan),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: CoopleTheme.cyan.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: CoopleTheme.cyan.withOpacity(0.3)),
                    ),
                    child: const Text(
                      'TIER 1: GPS GEOFENCE ARRIVED',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: CoopleTheme.cyan,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: CoopleTheme.purple.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      meetFormat,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFC084FC),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                'Welcome to $venueName!',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: CoopleTheme.textPrimary,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Meet: "$meetTitle"',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: CoopleTheme.pink,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'You have entered the certified 50m venue perimeter. Find a seat and keep Coople open on your table to initiate physical handshake.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  height: 1.5,
                  color: CoopleTheme.textMuted,
                ),
              ),

              const SizedBox(height: 28),

              // Local OS Push Notification Simulation Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.notifications_active_rounded, color: CoopleTheme.peach, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'High-Priority Wakeup Notification',
                            style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '"You\'ve arrived! Keep Coople open on your table to connect with your pair."',
                            style: TextStyle(fontSize: 12, color: CoopleTheme.textSecondary, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => vm.startBleScanning(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CoopleTheme.pink,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 8,
                    shadowColor: CoopleTheme.pink.withOpacity(0.5),
                  ),
                  child: Text(
                    'Take a Seat (Start BLE Sync)',
                    style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

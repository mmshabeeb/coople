import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../ui/core/theme/coople_theme.dart';
import '../../../../domain/models/encounter_state.dart';
import '../view_models/encounter_view_model.dart';

class DoubleBlindScreen extends StatelessWidget {
  const DoubleBlindScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EncounterViewModel>();

    return Scaffold(
      appBar: AppBar(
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

              // Heart Avatar
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: CoopleTheme.purple.withOpacity(0.15),
                  border: Border.all(color: CoopleTheme.purple.withOpacity(0.4), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: CoopleTheme.purple.withOpacity(0.2),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.favorite_rounded, size: 36, color: CoopleTheme.purple),
                ),
              ),

              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: CoopleTheme.purple.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: CoopleTheme.purple.withOpacity(0.3)),
                ),
                child: const Text(
                  'BUFFER CONCLUDED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: CoopleTheme.purple,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Connect on Coople?',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: CoopleTheme.textPrimary,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Your response is strictly private and processed double-blind. If either person passes, no notification is ever dispatched.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: CoopleTheme.textMuted, height: 1.45),
              ),

              const SizedBox(height: 28),

              // Peer preview pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: CoopleTheme.cyan,
                      child: Text(
                        vm.peerName.substring(0, 1),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${vm.peerName}, ${vm.peerAge}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                        Text(
                          vm.peerProfession,
                          style: TextStyle(fontSize: 11, color: CoopleTheme.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Actions
              if (vm.myDecision == RatingDecision.none) ...[
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => vm.submitRating(RatingDecision.connect),
                    icon: const Icon(Icons.check_circle_rounded, size: 20),
                    label: Text(
                      'Connect with ${vm.peerName}',
                      style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CoopleTheme.pink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 8,
                      shadowColor: CoopleTheme.pink.withOpacity(0.5),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => vm.submitRating(RatingDecision.pass),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Pass Gracefully (Silent Expire)', style: TextStyle(fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CoopleTheme.textSecondary,
                      side: const BorderSide(color: Colors.white24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(strokeWidth: 2, color: CoopleTheme.purple),
                      const SizedBox(height: 12),
                      Text(
                        'Encrypting and syncing mutual responses...',
                        style: TextStyle(fontSize: 13, color: CoopleTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

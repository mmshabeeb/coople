import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../ui/core/theme/coople_theme.dart';
import '../view_models/encounter_view_model.dart';

class LockoutBufferScreen extends StatelessWidget {
  const LockoutBufferScreen({super.key});

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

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
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),

              // Digital Lock Icon
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: CoopleTheme.rose.withOpacity(0.15),
                  border: Border.all(color: CoopleTheme.rose.withOpacity(0.4), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: CoopleTheme.rose.withOpacity(0.2),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.lock_rounded, size: 32, color: CoopleTheme.rose),
                ),
              ),

              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: CoopleTheme.rose.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: CoopleTheme.rose.withOpacity(0.3)),
                ),
                child: const Text(
                  'MANDATORY INTERACTION BUFFER',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: CoopleTheme.rose,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Put Down Your Phones',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: CoopleTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Digital chat is disabled. This buffer mandates genuine in-person face-to-face dialogue.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: CoopleTheme.textMuted),
              ),

              const SizedBox(height: 32),

              // Circular Countdown Timer
              Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white12, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: CoopleTheme.pink.withOpacity(0.15),
                      blurRadius: 30,
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _formatTime(vm.lockoutSecondsRemaining),
                        style: GoogleFonts.outfit(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        'human buffer',
                        style: TextStyle(fontSize: 12, color: CoopleTheme.textDim),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Curated Icebreaker Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CoopleTheme.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded, size: 16, color: CoopleTheme.peach),
                        const SizedBox(width: 8),
                        Text(
                          'Conversation Spark',
                          style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: CoopleTheme.peach),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '"Ask your pair about what first inspired them to pursue their current craft, or their all-time favorite city to explore on foot."',
                      style: TextStyle(fontSize: 13, height: 1.45, color: CoopleTheme.textSecondary),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Fast-Forward Simulation Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => vm.fastForwardLockout(),
                  icon: const Icon(Icons.fast_forward_rounded, size: 18),
                  label: const Text('Fast-Forward 15-Min Buffer →', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.08),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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

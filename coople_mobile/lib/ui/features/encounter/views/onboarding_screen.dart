import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../ui/core/theme/coople_theme.dart';
import '../view_models/encounter_view_model.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EncounterViewModel>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // Brand Logo
              Image.asset(
                'assets/images/coople_logo.png',
                height: 52,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 8),
              Text(
                'Meet your couple.',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: CoopleTheme.pink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Meet First, Match Later',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: CoopleTheme.textMuted,
                ),
              ),

              const SizedBox(height: 36),

              // Trust & Identity Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: CoopleTheme.bgCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                  boxShadow: [
                    BoxShadow(
                      color: CoopleTheme.purple.withOpacity(0.12),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_user_rounded, color: CoopleTheme.emerald, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Verified Identity Framework',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: CoopleTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Phone OTP
                    _buildVerificationRow(
                      icon: Icons.phone_android_rounded,
                      title: 'Phone & OTP Authenticated',
                      subtitle: vm.userPhone,
                      isVerified: vm.isOtpVerified,
                    ),
                    const Divider(color: Colors.white10, height: 20),

                    // Biometric
                    _buildVerificationRow(
                      icon: Icons.face_retouching_natural_rounded,
                      title: 'Biometric 3D Liveness Scan',
                      subtitle: 'Anti-spoofing facial model verified',
                      isVerified: vm.isBiometricVerified,
                    ),
                    const Divider(color: Colors.white10, height: 20),

                    // Zero GPS
                    _buildVerificationRow(
                      icon: Icons.location_off_rounded,
                      title: 'Zero GPS Storage Guarantee',
                      subtitle: 'Ephemeral geofence check in volatile RAM',
                      isVerified: true,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // User Info Preview
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: CoopleTheme.pink,
                      child: Text(
                        vm.userName.substring(0, 1),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${vm.userName}, ${vm.userAge}',
                          style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                        Text(
                          vm.userProfession,
                          style: TextStyle(fontSize: 12, color: CoopleTheme.textMuted),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: CoopleTheme.emerald.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: CoopleTheme.emerald.withOpacity(0.3)),
                      ),
                      child: const Text(
                        'TRUST: 98',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: CoopleTheme.emerald),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // CTA Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => vm.completeOnboarding(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CoopleTheme.pink,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 8,
                    shadowColor: CoopleTheme.pink.withOpacity(0.5),
                  ),
                  child: Text(
                    'Enter Coople Experience',
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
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

  Widget _buildVerificationRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isVerified,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: CoopleTheme.purple),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: CoopleTheme.textPrimary),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: CoopleTheme.textDim),
              ),
            ],
          ),
        ),
        Icon(
          isVerified ? Icons.check_circle_rounded : Icons.pending_rounded,
          size: 18,
          color: isVerified ? CoopleTheme.emerald : CoopleTheme.amber,
        ),
      ],
    );
  }
}

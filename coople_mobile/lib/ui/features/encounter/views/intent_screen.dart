import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../ui/core/theme/coople_theme.dart';
import '../view_models/encounter_view_model.dart';

class IntentScreen extends StatelessWidget {
  const IntentScreen({super.key});

  final List<Map<String, dynamic>> _vibes = const [
    {'label': 'Espresso & Work', 'icon': Icons.coffee_rounded},
    {'label': 'Art & Culture', 'icon': Icons.palette_rounded},
    {'label': 'Casual Conversation', 'icon': Icons.chat_bubble_outline_rounded},
    {'label': 'Book Exchange', 'icon': Icons.menu_book_rounded},
  ];

  final List<String> _timeSlots = const [
    'Today, 5:30 PM – 7:00 PM',
    'Tonight, 7:30 PM – 9:00 PM',
    'Tomorrow, 4:00 PM – 5:30 PM',
  ];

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
            tooltip: 'Reset Encounter',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Schedule Intent',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: CoopleTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Meet in person at verified partner venues before any digital chat.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: CoopleTheme.textMuted,
                ),
              ),

              const SizedBox(height: 24),

              // Vibe Selection
              Text(
                'SELECT CONTEXTUAL VIBE',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: CoopleTheme.textDim,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _vibes.map((v) {
                  final isSelected = vm.selectedVibe == v['label'];
                  return GestureDetector(
                    onTap: () => vm.setVibe(v['label'] as String),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? CoopleTheme.pink.withOpacity(0.18) : Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? CoopleTheme.pink : Colors.white10,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(v['icon'] as IconData, size: 16, color: isSelected ? CoopleTheme.pink : CoopleTheme.textMuted),
                          const SizedBox(width: 6),
                          Text(
                            v['label'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? Colors.white : CoopleTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // Active Micro-Time Slot
              Text(
                'ACTIVE AVAILABILITY WINDOW',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: CoopleTheme.textDim,
                ),
              ),
              const SizedBox(height: 10),
              Column(
                children: _timeSlots.map((slot) {
                  final isSelected = vm.selectedTimeSlot == slot;
                  return GestureDetector(
                    onTap: () => vm.setTimeSlot(slot),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? CoopleTheme.purple.withOpacity(0.15) : Colors.white.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? CoopleTheme.purple : Colors.white10,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                            color: isSelected ? CoopleTheme.purple : CoopleTheme.textDim,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            slot,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? Colors.white : CoopleTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 18),

              // Target Partner Venue Card
              Text(
                'DESTINATION PARTNER HOTSPOT',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: CoopleTheme.textDim,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CoopleTheme.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: CoopleTheme.pink.withOpacity(0.25)),
                  boxShadow: [
                    BoxShadow(
                      color: CoopleTheme.pink.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.storefront_rounded, color: CoopleTheme.pink, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            vm.selectedVenue.name,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: CoopleTheme.emerald.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'GEOFENCE ACTIVE',
                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: CoopleTheme.emerald),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${vm.selectedVenue.address}, ${vm.selectedVenue.city}',
                      style: TextStyle(fontSize: 12, color: CoopleTheme.textMuted),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_offer_rounded, size: 14, color: CoopleTheme.amber),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              vm.selectedVenue.currentPerk,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: CoopleTheme.amber),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Heading Out Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => vm.confirmIntent(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CoopleTheme.pink,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 8,
                    shadowColor: CoopleTheme.pink.withOpacity(0.5),
                  ),
                  child: Text(
                    'I\'m Heading Out to The Roastery',
                    style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

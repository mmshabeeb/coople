import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/coople_theme.dart';
import '../../encounter/view_models/encounter_view_model.dart';
import '../../../../domain/models/encounter_state.dart';

class SpotsScreen extends StatelessWidget {
  const SpotsScreen({super.key});

  final List<Map<String, dynamic>> _spots = const [
    {
      'name': 'HugaMug Cafe',
      'category': 'Specialty Coffee & Workspace',
      'address': 'PT Usha Road, Near 4th Gate, Kozhikode',
      'distance': '1.4 km away',
      'activeSingles': 14,
      'perk': '15% Off Single-Origin Pour Overs',
      'rating': 4.8,
      'badge': 'TOP SPOT',
    },
    {
      'name': 'Calicut Beach Promenade',
      'category': 'Oceanfront & Sunset Walkway',
      'address': 'Beach Road, Near South Pier, Kozhikode',
      'distance': '2.1 km away',
      'activeSingles': 28,
      'perk': 'Complimentary Tender Coconut at Gate 2',
      'rating': 4.9,
      'badge': 'TRENDING',
    },
    {
      'name': 'Palaxi Cinemas, HiLITE Mall',
      'category': 'Cinema & Entertainment Complex',
      'address': 'HiLITE City, NH 66 Bypass, Kozhikode',
      'distance': '4.5 km away',
      'activeSingles': 19,
      'perk': '20% Off Gourmet Popcorn & Beverage Combo',
      'rating': 4.7,
      'badge': 'PREMIUM',
    },
    {
      'name': 'The Roastery & Artisan Lab',
      'category': 'Artisanal Roastery & Roastery Lab',
      'address': 'Beach Road Cultural District, Kozhikode',
      'distance': '1.9 km away',
      'activeSingles': 12,
      'perk': 'Flat 15% Off on Artisanal Brews',
      'rating': 4.8,
      'badge': 'CERTIFIED',
    },
    {
      'name': 'Thondayad Bypass Corridor',
      'category': 'Scenic Drive & Midnight Pit Stop',
      'address': 'Cyberpark Junction to Mini Bypass, Kozhikode',
      'distance': '3.2 km away',
      'activeSingles': 9,
      'perk': 'Free Midnight Cold Brew Refill',
      'rating': 4.6,
      'badge': 'NIGHT OWL',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final encounterVm = context.read<EncounterViewModel>();

    return Scaffold(
      backgroundColor: CoopleTheme.bgDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Partner Spots',
                        style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'Verified in-person encounter hubs in Kozhikode',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: CoopleTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF10B981).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '82 Active Singles',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF34D399),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Spots List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 80),
                itemCount: _spots.length,
                itemBuilder: (context, index) {
                  final spot = _spots[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: CoopleTheme.bgCard,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color:
                                    CoopleTheme.pink.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                spot['badge'],
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: CoopleTheme.pink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              spot['category'],
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: CoopleTheme.textMuted,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                const Icon(Icons.star,
                                    color: Color(0xFFFBBF24), size: 14),
                                const SizedBox(width: 3),
                                Text(
                                  '${spot['rating']}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Text(
                          spot['name'],
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                color: CoopleTheme.pink, size: 14),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${spot['address']} • ${spot['distance']}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Perk Container
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFFFEF08A).withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFFBBF24)
                                  .withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text('🏷️', style: TextStyle(fontSize: 12)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  spot['perk'],
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFFDE047),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Bottom action row
                        Row(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.group,
                                    color: Color(0xFF60A5FA), size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '${spot['activeSingles']} singles nearby',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CoopleTheme.pink,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                              ),
                              icon: const Icon(Icons.radar,
                                  color: Colors.white, size: 14),
                              label: Text(
                                'Check-In',
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              onPressed: () {
                                encounterVm.setStage(EncounterStage.arrived);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

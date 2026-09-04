import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../domain/models/meet_model.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../core/theme/coople_theme.dart';
import '../view_models/meets_view_model.dart';
import '../../encounter/view_models/encounter_view_model.dart';

class MeetDetailsSheet extends StatelessWidget {
  final Meet meet;
  final MeetsViewModel viewModel;
  final VoidCallback onStartPhysicalEncounter;

  const MeetDetailsSheet({
    super.key,
    required this.meet,
    required this.viewModel,
    required this.onStartPhysicalEncounter,
  });

  @override
  Widget build(BuildContext context) {
    final user = viewModel.currentUser;
    final match = viewModel.getMatchFor(meet);
    final isJoined = meet.attendees.any((a) => a.userId == user.id);
    final canJoin = meet.isSlotAvailableFor(user.gender);

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: CoopleTheme.bgCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: CoopleTheme.purple.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  meet.format.label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFC084FC),
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white70),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Title
          Text(
            meet.title,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 6),

          // Spot & Distance
          Row(
            children: [
              const Icon(Icons.location_on, color: CoopleTheme.pink, size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${meet.spotName} • ${meet.spotAddress}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // Scheduled Time
          Row(
            children: [
              Icon(Icons.schedule, color: CoopleTheme.textMuted, size: 16),
              const SizedBox(width: 4),
              Text(
                meet.scheduledTime,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: CoopleTheme.textMuted,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // MATCHING ENGINE BREAKDOWN CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          CoopleTheme.pink.withValues(alpha: 0.15),
                          CoopleTheme.purple.withValues(alpha: 0.15),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: CoopleTheme.pink.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.bolt,
                                color: CoopleTheme.pink, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '${match.scorePct.toInt()}% Compatibility Match',
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          match.rationale,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: Colors.white70,
                            height: 1.4,
                          ),
                        ),
                        if (match.sharedInterests.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: match.sharedInterests.map((interest) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color:
                                      CoopleTheme.pink.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '✓ #$interest',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: CoopleTheme.pink,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // PURPOSE & CONTEXT
                  Text(
                    'Purpose & Vibe',
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    meet.purpose,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ATTENDEES & GENDER BALANCE
                  Row(
                    children: [
                      Text(
                        'Attendees & Ratio',
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${meet.attendees.length}/${meet.totalCapacity} Joined',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: CoopleTheme.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Attendees list
                  ...meet.attendees.map((attendee) {
                    final isMe = attendee.userId == user.id;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isMe
                              ? CoopleTheme.pink.withValues(alpha: 0.5)
                              : Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: attendee.gender == Gender.male
                                ? const Color(0xFF60A5FA).withValues(alpha: 0.3)
                                : const Color(0xFFF472B6)
                                    .withValues(alpha: 0.3),
                            child: Text(
                              attendee.name.isNotEmpty ? attendee.name[0] : '?',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      isMe
                                          ? '${attendee.name} (You)'
                                          : attendee.name,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    if (attendee.isHost) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: CoopleTheme.purple
                                              .withValues(alpha: 0.3),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: const Text(
                                          'HOST',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFC084FC),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  '${attendee.gender.label} • Age ${attendee.age}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: CoopleTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            attendee.gender.icon,
                            style: TextStyle(
                              fontSize: 18,
                              color: attendee.gender == Gender.male
                                  ? const Color(0xFF60A5FA)
                                  : const Color(0xFFF472B6),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  // Open Slots Placeholders
                  if (meet.maleCapacity > meet.maleAttendeesCount) ...[
                    _buildOpenSlotCard(
                      gender: Gender.male,
                      count: meet.maleCapacity - meet.maleAttendeesCount,
                    ),
                  ],
                  if (meet.femaleCapacity > meet.femaleAttendeesCount) ...[
                    _buildOpenSlotCard(
                      gender: Gender.female,
                      count: meet.femaleCapacity - meet.femaleAttendeesCount,
                    ),
                  ],

                  // Venue Perk Banner
                  if (meet.perkBadge.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF08A).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFFBBF24).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Text('🏷️', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Partner Venue Perk',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFFBBF24),
                                  ),
                                ),
                                Text(
                                  meet.perkBadge,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: const Color(0xFFFDE047),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // ACTIONS
          if (isJoined) ...[
            // Start In-Person Encounter
            Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [CoopleTheme.pink, CoopleTheme.purple],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: CoopleTheme.pink.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  try {
                    context.read<EncounterViewModel>().setActiveMeet(meet);
                  } catch (_) {}
                  onStartPhysicalEncounter();
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.radar, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      'Check-in & Start BLE Radar',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else if (canJoin) ...[
            // Join Meet Button
            Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  final ok = viewModel.joinMeet(meet.id);
                  if (ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: CoopleTheme.bgCard,
                        content: Text(
                          '🎉 You joined "${meet.title}"! See you at ${meet.spotName}.',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                    Navigator.pop(context);
                  }
                },
                child: Text(
                  '✋ Join This Meet (${user.gender.label} Slot)',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ] else ...[
            // Slot unavailable
            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              alignment: Alignment.center,
              child: Text(
                '${user.gender.label} slots are currently filled for this format',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: CoopleTheme.textMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOpenSlotCard({required Gender gender, required int count}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.04),
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white.withValues(alpha: 0.06),
            child: Text(
              '+',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$count Open ${gender.label} Slot${count > 1 ? 's' : ''}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: CoopleTheme.textMuted,
            ),
          ),
          const Spacer(),
          Text(
            gender.icon,
            style: TextStyle(
              fontSize: 16,
              color: gender == Gender.male
                  ? const Color(0xFF60A5FA).withValues(alpha: 0.5)
                  : const Color(0xFFF472B6).withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

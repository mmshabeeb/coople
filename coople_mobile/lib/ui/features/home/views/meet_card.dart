import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../domain/models/meet_model.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../core/theme/coople_theme.dart';
import '../view_models/meets_view_model.dart';

class MeetCard extends StatelessWidget {
  final Meet meet;
  final MeetsViewModel viewModel;
  final VoidCallback onTap;

  const MeetCard({
    super.key,
    required this.meet,
    required this.viewModel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final match = viewModel.getMatchFor(meet);
    final user = viewModel.currentUser;
    final isSlotOpen = meet.isSlotAvailableFor(user.gender);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: CoopleTheme.bgCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: match.scorePct >= 85
                ? CoopleTheme.pink.withValues(alpha: 0.35)
                : Colors.white.withValues(alpha: 0.08),
            width: match.scorePct >= 85 ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: match.scorePct >= 85
                  ? CoopleTheme.pink.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.3),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Category & Format Badge + Match Score Pill
            Row(
              children: [
                // Format Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: CoopleTheme.purple.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: CoopleTheme.purple.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    meet.format.shortBadge,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFC084FC),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Category Tag
                Text(
                  meet.category,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: CoopleTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const Spacer(),

                // Match Score Pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        CoopleTheme.pink.withValues(alpha: 0.85),
                        CoopleTheme.purple.withValues(alpha: 0.85),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: CoopleTheme.pink.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt, color: Colors.white, size: 14),
                      const SizedBox(width: 2),
                      Text(
                        '${meet.matchScore.toInt()}% Match',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Title
            Text(
              meet.title,
              style: GoogleFonts.outfit(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.2,
              ),
            ),

            const SizedBox(height: 6),

            // Spot & Distance
            Row(
              children: [
                const Icon(
                  Icons.location_on,
                  color: CoopleTheme.pink,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${meet.spotName} • ${meet.distanceKm} km away',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFF1F5F9),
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
                Icon(
                  Icons.schedule,
                  color: CoopleTheme.textMuted,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  meet.scheduledTime,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: CoopleTheme.textMuted,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Gender Slots Composition Indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Row(
                children: [
                  // Male indicator
                  Row(
                    children: [
                      const Text(
                        '♂',
                        style: TextStyle(
                          color: Color(0xFF60A5FA),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${meet.maleAttendeesCount}/${meet.maleCapacity}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),

                  // Female indicator
                  Row(
                    children: [
                      const Text(
                        '♀',
                        style: TextStyle(
                          color: Color(0xFFF472B6),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${meet.femaleAttendeesCount}/${meet.femaleCapacity}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Open Slot Badge for current user
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isSlotOpen
                          ? const Color(0xFF10B981).withValues(alpha: 0.15)
                          : Colors.red.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isSlotOpen
                          ? '${user.gender.label} slot open'
                          : 'Format full for ${user.gender.label}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isSlotOpen
                            ? const Color(0xFF34D399)
                            : const Color(0xFFF87171),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Shared / Required Interests Chips
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: meet.requiredInterests.map((interest) {
                final isShared = match.sharedInterests.contains(interest);
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isShared
                        ? CoopleTheme.pink.withValues(alpha: 0.15)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isShared
                          ? CoopleTheme.pink.withValues(alpha: 0.5)
                          : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    '#$interest',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight:
                          isShared ? FontWeight.w700 : FontWeight.normal,
                      color: isShared ? CoopleTheme.pink : CoopleTheme.textMuted,
                    ),
                  ),
                );
              }).toList(),
            ),

            // Venue Perk if present
            if (meet.perkBadge.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF08A).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFFBBF24).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Text('☕', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        meet.perkBadge,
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
            ],
          ],
        ),
      ),
    );
  }
}

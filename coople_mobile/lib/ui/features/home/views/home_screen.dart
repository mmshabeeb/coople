import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/coople_theme.dart';
import '../view_models/meets_view_model.dart';
import '../../../../domain/models/meet_model.dart';
import 'meet_card.dart';
import 'create_meet_sheet.dart';
import 'meet_details_sheet.dart';
import '../../profile/views/profile_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onStartPhysicalEncounter;

  const HomeScreen({super.key, required this.onStartPhysicalEncounter});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MeetsViewModel>();
    final user = viewModel.currentUser;
    final meets = viewModel.filteredMeets;
    final trendingMeets = viewModel.meets;

    return Scaffold(
      backgroundColor: CoopleTheme.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            // PINNED TOP HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  // Coople Logo
                  Image.asset(
                    'assets/images/coople_logo.png',
                    height: 36,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 8),

                  // Location Tag
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: CoopleTheme.pink,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${user.city} 📍',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Profile Icon with Trust Pill
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfileScreen(viewModel: viewModel),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: CoopleTheme.purple.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: CoopleTheme.purple.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor:
                                    CoopleTheme.pink.withValues(alpha: 0.4),
                                child: Text(
                                  user.name.isNotEmpty ? user.name[0] : 'M',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF10B981),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${user.trustScore}% Trust',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFC084FC),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // SCROLLABLE BODY
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // 1. TOP BANNER: TRENDING MEETS IN CALICUT
                  _buildTrendingBanner(context, viewModel, trendingMeets),

                  const SizedBox(height: 16),

                  // 2. EXPLORE FEED HEADER
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Text(
                          'Explore Meets',
                          style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${meets.length} available',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: CoopleTheme.textMuted,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: CoopleTheme.pink.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Meet First, Match Later',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: CoopleTheme.pink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 3. HORIZONTAL FILTER TABS
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        _buildFilterTab(viewModel, 'All'),
                        _buildFilterTab(viewModel, '1 on 1'),
                        _buildFilterTab(viewModel, '2M + 2F'),
                        _buildFilterTab(viewModel, 'Equal Group'),
                        _buildFilterTab(viewModel, 'Top Matches'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 4. MEETS LIST FEED
                  if (meets.isEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 40),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.explore_off,
                              color: Colors.white.withValues(alpha: 0.3),
                              size: 48,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No meets found in this category.',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                color: CoopleTheme.textMuted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CoopleTheme.pink,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.add, color: Colors.white),
                              label: const Text(
                                'Create the first one!',
                                style: TextStyle(color: Colors.white),
                              ),
                              onPressed: () =>
                                  _openCreateMeetSheet(context, viewModel),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                      child: Column(
                        children: meets.map((meet) {
                          return MeetCard(
                            meet: meet,
                            viewModel: viewModel,
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => MeetDetailsSheet(
                                  meet: meet,
                                  viewModel: viewModel,
                                  onStartPhysicalEncounter:
                                      onStartPhysicalEncounter,
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),

      // PLUS BUTTON TO CREATE A MEET
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 64), // float above bottom nav
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [CoopleTheme.pink, CoopleTheme.purple],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: CoopleTheme.pink.withValues(alpha: 0.45),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: InkWell(
            onTap: () => _openCreateMeetSheet(context, viewModel),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add_circle, color: Colors.white, size: 22),
                const SizedBox(width: 8),
                Text(
                  'Create Meet',
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Top Horizontal Banner: Trending Meets in Calicut
  Widget _buildTrendingBanner(
    BuildContext context,
    MeetsViewModel viewModel,
    List<Meet> trendingMeets,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Row(
            children: [
              Text(
                '🔥 Trending Meets',
                style: GoogleFonts.outfit(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFF59E0B).withValues(alpha: 0.25),
                      CoopleTheme.pink.withValues(alpha: 0.25),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.flash_on,
                        color: Color(0xFFFBBF24), size: 12),
                    const SizedBox(width: 2),
                    Text(
                      'Filling Fast in Calicut',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFDE047),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Horizontal Banner Carousel
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: trendingMeets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final meet = trendingMeets[index];
              final match = viewModel.getMatchFor(meet);
              final String rankBadge = index == 0
                  ? '👑 #1 SPOT'
                  : index == 1
                      ? '🔥 HOTSPOT'
                      : '⚡ TOP MATCH';

              return InkWell(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => MeetDetailsSheet(
                      meet: meet,
                      viewModel: viewModel,
                      onStartPhysicalEncounter: onStartPhysicalEncounter,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  width: 300,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF28113E).withValues(alpha: 0.95),
                        const Color(0xFF160A28).withValues(alpha: 0.95),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: index == 0
                          ? CoopleTheme.pink.withValues(alpha: 0.6)
                          : Colors.white.withValues(alpha: 0.12),
                      width: index == 0 ? 1.5 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: index == 0
                            ? CoopleTheme.pink.withValues(alpha: 0.2)
                            : Colors.black.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Row: Rank Badge + Match % Pill
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: index == 0
                                  ? CoopleTheme.pink.withValues(alpha: 0.25)
                                  : CoopleTheme.purple.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              rankBadge,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: index == 0
                                    ? CoopleTheme.pink
                                    : const Color(0xFFC084FC),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [CoopleTheme.pink, CoopleTheme.purple],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${match.scorePct.toInt()}% Match',
                              style: GoogleFonts.outfit(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Title
                      Text(
                        meet.title,
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 4),

                      // Spot & Distance
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              color: CoopleTheme.pink, size: 13),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${meet.spotName} • ${meet.distanceKm} km',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),

                      // Bottom Row: Time & Slot availability
                      Row(
                        children: [
                          Icon(Icons.schedule,
                              color: CoopleTheme.textMuted, size: 12),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              meet.scheduledTime.split('•').last.trim(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: CoopleTheme.textMuted,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981)
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${meet.format.shortBadge} • Open',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF34D399),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openCreateMeetSheet(BuildContext context, MeetsViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateMeetSheet(viewModel: viewModel),
    );
  }

  Widget _buildFilterTab(MeetsViewModel viewModel, String title) {
    final isSelected = viewModel.activeFilter == title;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => viewModel.setFilter(title),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? CoopleTheme.pink
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? CoopleTheme.pink
                  : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : CoopleTheme.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

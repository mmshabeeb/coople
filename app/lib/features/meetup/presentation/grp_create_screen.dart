import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/utils/verify_gate.dart';
import '../../../core/widgets/coople_icons.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../data/meetup_repository.dart';
import 'create_pickers.dart';

class GrpCreateScreen extends ConsumerStatefulWidget {
  const GrpCreateScreen({super.key});

  @override
  ConsumerState<GrpCreateScreen> createState() => _GrpCreateScreenState();
}

class _GrpCreateScreenState extends ConsumerState<GrpCreateScreen> {
  int? _vibeId;
  int? _interestId;
  int? _venueId;
  int? _spotId;
  int _size = 3;
  bool _approveEach = true;
  bool _submitting = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(createCatalogProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: catalogAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: CoopleColors.pink),
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(20),
            child: CoopleErrorBanner(message: err.toString()),
          ),
          data: (catalog) {
            final grpVibes =
                catalog.vibes.where((v) => v.maxSize >= 2).toList();
            final vibe = grpVibes.firstWhere(
              (v) => v.id == _vibeId,
              orElse: () => grpVibes.first,
            );
            final minAllowed = math.max(2, vibe.minSize);
            final maxAllowed =
                math.min(catalog.groupSizeCap, vibe.maxSize);
            final size = _size.clamp(minAllowed, maxAllowed);

            final matchingVenues = catalog.venues
                .where(
                  (ve) =>
                      vibe.venueTypes.isEmpty ||
                      vibe.venueTypes.contains(ve.type),
                )
                .toList();
            final venue = matchingVenues.firstWhere(
              (ve) => ve.id == _venueId,
              orElse: () => matchingVenues.isNotEmpty
                  ? matchingVenues.first
                  : catalog.venues.first,
            );
            final spots = catalog.spotsByVenue[venue.id] ?? const [];
            final spot = spots.isEmpty
                ? null
                : spots.firstWhere(
                    (s) => s.id == _spotId,
                    orElse: () => spots.first,
                  );
            Interest? selectedInterest;
            if (_interestId != null) {
              for (final item in catalog.interests) {
                if (item.id == _interestId) selectedInterest = item;
              }
            }

            final isMan = catalog.myGender == 'man';
            final menOpen = isMan ? size - 1 : size;
            final womenOpen = isMan ? size : size - 1;

            final startsAt = DateTime.now().add(const Duration(days: 2));
            final startHour =
                int.tryParse(vibe.windowStart.split(':').first) ?? 8;
            final scheduled = DateTime(
              startsAt.year,
              startsAt.month,
              startsAt.day,
              startHour + 1,
              0,
            );

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      CoopleBackButton(
                        size: 44,
                        onPressed: () => context.pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'GROUP MEETUP',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: CoopleColors.peach,
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              'Plan a group meetup',
                              style: theme.textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'VIBE & INTEREST',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.muted,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          key: const Key('grp_pick_vibe_btn'),
                          onTap: () async {
                            final picked = await Navigator.of(context)
                                .push<VibeInterestSelection>(
                              MaterialPageRoute(
                                builder: (_) => VibeInterestPickerPage(
                                  vibes: grpVibes,
                                  interests: catalog.interests,
                                  initialVibeId: vibe.id,
                                  initialInterestId: selectedInterest?.id,
                                ),
                              ),
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _vibeId = picked.vibeId;
                                _interestId = picked.interestId;
                                _venueId = null;
                                _spotId = null;
                                _error = null;
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: CoopleColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: CoopleColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: CoopleSvgPaths.vibeColor(vibe.icon),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: CoopleIcon(
                                    svgPath: CoopleSvgPaths.vibePath(vibe.icon),
                                    size: 20,
                                    color: CoopleColors.bg,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        vibe.name,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        selectedInterest != null
                                            ? 'Interest: ${selectedInterest.name}'
                                            : 'Tap to pick vibe & interest',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: CoopleColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: CoopleColors.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          key: const Key('grp_pick_spot_btn'),
                          onTap: () async {
                            final picked = await Navigator.of(context)
                                .push<SpotLocationSelection>(
                              MaterialPageRoute(
                                builder: (_) => SpotLocationPickerPage(
                                  venues: matchingVenues,
                                  spotsByVenue: catalog.spotsByVenue,
                                  initialVenueId: venue.id,
                                  initialSpotId: spot?.id,
                                ),
                              ),
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _venueId = picked.venueId;
                                _spotId = picked.spotId;
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: CoopleColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: CoopleColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: CoopleColors.selectedBg,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.place_outlined,
                                    size: 20,
                                    color: CoopleColors.peach,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        venue.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${venue.area}${spot != null ? ' · ${spot.name}' : ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: CoopleColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: CoopleColors.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: CoopleColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: CoopleColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  CoopleSelectChip(
                                    key: const Key('grp_size_dec'),
                                    label: '−',
                                    pill: true,
                                    selected: false,
                                    onTap: () => setState(() {
                                      _size = math.max(minAllowed, size - 1);
                                    }),
                                  ),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Text(
                                          '$size + $size',
                                          key: const Key('grp_size_label'),
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.headlineLarge
                                              ?.copyWith(
                                            fontSize: 30,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          '${size * 2} people · $minAllowed+$minAllowed to $maxAllowed+$maxAllowed',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: CoopleColors.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  CoopleSelectChip(
                                    key: const Key('grp_size_inc'),
                                    label: '+',
                                    pill: true,
                                    selected: false,
                                    onTap: () => setState(() {
                                      _size = math.min(maxAllowed, size + 1);
                                    }),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'MEN · $menOpen OPEN',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CoopleColors.lavender,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: List.generate(
                                  size,
                                  (i) => _SeatCircle(
                                    isHost: i == 0 && isMan,
                                    color: CoopleColors.lavender,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'WOMEN · $womenOpen OPEN',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CoopleColors.peach,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: List.generate(
                                  size,
                                  (i) => _SeatCircle(
                                    isHost: i == 0 && !isMan,
                                    color: CoopleColors.peach,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'SPOT AND TIME',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.muted,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: CoopleColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: CoopleColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${venue.name}${spot != null ? ' · ${spot.name}' : ''}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                DateFormat('EEE, d MMM · h:mm a')
                                    .format(scheduled),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'JOINING',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.muted,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: CoopleSelectChip(
                                label: 'I approve each request',
                                pill: true,
                                selected: _approveEach,
                                onTap: () =>
                                    setState(() => _approveEach = true),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: CoopleSelectChip(
                                label: 'Auto-accept verified',
                                pill: true,
                                selected: !_approveEach,
                                onTap: () =>
                                    setState(() => _approveEach = false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: CoopleColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: CoopleColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'GROUP RULES',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CoopleColors.peach,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '• Goes ahead only at $size+$size. Cut-off: 3 hours before.\n'
                                '• Not full by then? Shrink to a smaller even size, or cancel with no penalty.\n'
                                '• Talk timer: 15 minutes after everyone taps "We\'ve met".\n'
                                '• Everyone picks Connect or Pass for each person of the other gender.',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: CoopleColors.subtext,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          CoopleErrorBanner(message: _error!),
                        ],
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
                  decoration: const BoxDecoration(
                    color: CoopleColors.surfaceLow,
                    border: Border(top: BorderSide(color: CoopleColors.border)),
                  ),
                  child: CooplePrimaryButton(
                    label: 'Publish $size+$size ${vibe.name.toLowerCase()}',
                    loading: _submitting,
                    onPressed: () async {
                      final allowed = await requireSelfieVerification(
                        context,
                        ref,
                        action: 'host a meetup',
                      );
                      if (!allowed) return;
                      setState(() {
                        _submitting = true;
                        _error = null;
                      });
                      try {
                        final id = await ref
                            .read(meetupRepositoryProvider)
                            .createMeetup(
                              vibeId: vibe.id,
                              venueId: venue.id,
                              spotId: spot?.id,
                              startsAt: scheduled,
                              size: size,
                              approveEach: _approveEach,
                            );
                        if (context.mounted) {
                          context.go('/meetup/$id/host');
                        }
                      } catch (e) {
                        setState(() => _error = formatAppError(e));
                      } finally {
                        if (mounted) setState(() => _submitting = false);
                      }
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SeatCircle extends StatelessWidget {
  const _SeatCircle({required this.isHost, required this.color});

  final bool isHost;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isHost ? color : Colors.transparent,
        shape: BoxShape.circle,
        border: isHost ? null : Border.all(color: color, width: 2),
      ),
      alignment: Alignment.center,
      child: isHost
          ? const Text(
              'You',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: CoopleColors.bg,
              ),
            )
          : null,
    );
  }
}

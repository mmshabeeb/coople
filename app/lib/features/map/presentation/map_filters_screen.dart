import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../domain/map_models.dart';
import 'discovery_controller.dart';

class MapFiltersScreen extends ConsumerWidget {
  const MapFiltersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(discoveryFilterProvider);
    final ctrl = ref.read(discoveryFilterProvider.notifier);
    final snapshotAsync = ref.watch(discoverySnapshotProvider);
    final theme = Theme.of(context);

    final matchCount = snapshotAsync.asData?.value.meetups.length ?? 0;
    final vibes = snapshotAsync.asData?.value.vibes ?? const [];

    return Scaffold(
      body: SafeArea(
        child: Column(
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MAP',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CoopleColors.peach,
                          letterSpacing: 0.4,
                        ),
                      ),
                      Text(
                        'Filters',
                        style: theme.textTheme.titleLarge,
                      ),
                    ],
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
                    _FilterSection(
                      title: 'WHEN',
                      children: [
                        for (final w in WhenFilter.values)
                          CoopleSelectChip(
                            label: w.label,
                            pill: true,
                            selected: filters.when == w,
                            onTap: () => ctrl.setWhen(w),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _FilterSection(
                      title: 'TIME OF DAY',
                      children: [
                        for (final t in TimeOfDayFilter.values)
                          CoopleSelectChip(
                            label: t.label,
                            pill: true,
                            selected: filters.timeOfDay == t,
                            onTap: () => ctrl.toggleTimeOfDay(t),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (vibes.isNotEmpty) ...[
                      _FilterSection(
                        title: 'VIBES',
                        children: [
                          for (final v in vibes)
                            CoopleSelectChip(
                              label: v.name,
                              pill: true,
                              selected: filters.vibeId == v.id,
                              onTap: () => ctrl.setVibeId(
                                filters.vibeId == v.id ? null : v.id,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                    ],
                    _FilterSection(
                      title: 'FORMAT',
                      note: '1+1 = private · small group = 2+2 to 4+4 · big group = 5+5',
                      children: [
                        for (final f in FormatFilter.values)
                          CoopleSelectChip(
                            label: f.label,
                            pill: true,
                            selected: filters.formats.contains(f),
                            onTap: () => ctrl.toggleFormat(f),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _FilterSection(
                      title: 'SPOTS AND SEATS',
                      note: 'Seats for me hides meetups where your gender is full.',
                      children: [
                        CoopleSelectChip(
                          label: '★ My spots only',
                          pill: true,
                          selected: filters.onlyMySpots,
                          onTap: ctrl.toggleMySpots,
                        ),
                        CoopleSelectChip(
                          label: 'Partner venues',
                          pill: true,
                          selected: filters.partnerOnly,
                          onTap: ctrl.togglePartnerOnly,
                        ),
                        CoopleSelectChip(
                          label: 'Seats for me',
                          pill: true,
                          selected: filters.seatsForMe,
                          onTap: ctrl.toggleSeatsForMe,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _FilterSection(
                      title: 'DISTANCE',
                      children: [
                        for (final km in const [2, 5, 10, 15])
                          CoopleSelectChip(
                            label: '$km km',
                            pill: true,
                            selected: filters.radiusKm == km,
                            onTap: () => ctrl.setRadiusKm(km),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _FilterSection(
                      title: 'HOST',
                      children: [
                        CoopleSelectChip(
                          label: '4.5+ host score',
                          pill: true,
                          selected: filters.minHostScore != null,
                          onTap: ctrl.toggleMinHostScore,
                        ),
                        CoopleSelectChip(
                          label: '0 no-shows',
                          pill: true,
                          selected: filters.zeroNoShows,
                          onTap: ctrl.toggleZeroNoShows,
                        ),
                        CoopleSelectChip(
                          label: 'Ages 22–30',
                          pill: true,
                          selected: filters.age22To30,
                          onTap: ctrl.toggleAge22To30,
                        ),
                      ],
                    ),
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
              child: Row(
                children: [
                  SizedBox(
                    width: 110,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: ctrl.reset,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CoopleColors.text,
                        side: const BorderSide(color: CoopleColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CooplePrimaryButton(
                      label: 'Show $matchCount meetups',
                      onPressed: () => context.pop(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.title,
    required this.children,
    this.note,
  });

  final String title;
  final List<Widget> children;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: CoopleColors.muted,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: children),
        if (note != null) ...[
          const SizedBox(height: 6),
          Text(
            note!,
            style: const TextStyle(fontSize: 12, color: CoopleColors.muted),
          ),
        ],
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_icons.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../data/discovery_repository.dart';
import 'discovery_controller.dart';

class MapAlertsScreen extends ConsumerStatefulWidget {
  const MapAlertsScreen({super.key});

  @override
  ConsumerState<MapAlertsScreen> createState() => _MapAlertsScreenState();
}

class _MapAlertsScreenState extends ConsumerState<MapAlertsScreen> {
  final Map<int, Set<String>> _localPrefs = {};

  static const _alertKinds = [
    'Any format',
    '1+1 only',
    'Groups only',
    'Mornings',
    'Evenings',
  ];

  @override
  Widget build(BuildContext context) {
    final spotsAsync = ref.watch(mySpotsAlertsProvider);
    final theme = Theme.of(context);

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
                        'SPOT ALERTS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CoopleColors.peach,
                          letterSpacing: 0.4,
                        ),
                      ),
                      Text('My spots', style: theme.textTheme.titleLarge),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: spotsAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: CoopleColors.pink),
                ),
                error: (err, _) => Padding(
                  padding: const EdgeInsets.all(20),
                  child: CoopleErrorBanner(message: err.toString()),
                ),
                data: (spots) {
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      for (final spot in spots) ...[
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
                                children: [
                                  const CoopleIcon(
                                    svgPath: CoopleSvgPaths.star,
                                    size: 18,
                                    color: CoopleColors.peach,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          spot.name,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          '${spot.area} · ${spot.label}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: CoopleColors.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  CoopleSelectChip(
                                    label: spot.notify
                                        ? 'Alerts on'
                                        : 'Alerts off',
                                    pill: true,
                                    selected: spot.notify,
                                    onTap: () async {
                                      await ref
                                          .read(discoveryRepositoryProvider)
                                          .setSpotFollow(
                                            spot.venueId,
                                            true,
                                            notify: !spot.notify,
                                          );
                                      ref.invalidate(mySpotsAlertsProvider);
                                    },
                                  ),
                                ],
                              ),
                              if (spot.notify) ...[
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final kind in _alertKinds)
                                      CoopleSelectChip(
                                        label: kind,
                                        pill: true,
                                        selected: (_localPrefs[spot.venueId] ??
                                                {'Any format'})
                                            .contains(kind),
                                        onTap: () {
                                            setState(() {
                                              final cur = Set<String>.from(
                                                _localPrefs[spot.venueId] ??
                                                    {'Any format'},
                                              );
                                              const fmtGroup = {
                                                'Any format',
                                                '1+1 only',
                                                'Groups only',
                                              };
                                              if (fmtGroup.contains(kind)) {
                                                cur.removeAll(fmtGroup);
                                                cur.add(kind);
                                              } else {
                                                if (cur.contains(kind)) {
                                                  cur.remove(kind);
                                                } else {
                                                  cur.add(kind);
                                                }
                                              }
                                              _localPrefs[spot.venueId] = cur;
                                            });
                                            final cur =
                                                _localPrefs[spot.venueId] ??
                                                    {'Any format'};
                                            final fmt = cur.contains('1+1 only')
                                                ? 'one_on_one'
                                                : cur.contains('Groups only')
                                                    ? 'group'
                                                    : 'any';
                                            final times = <String>[
                                              if (cur.contains('Mornings') ||
                                                  (!cur.contains('Mornings') &&
                                                      !cur.contains('Evenings')))
                                                'morning',
                                              if (cur.contains('Evenings') ||
                                                  (!cur.contains('Mornings') &&
                                                      !cur.contains('Evenings')))
                                                'evening',
                                            ];
                                            ref
                                                .read(
                                                  discoveryRepositoryProvider,
                                                )
                                                .setSpotAlertPrefs(
                                                  venueId: spot.venueId,
                                                  notify: spot.notify,
                                                  formatPref: fmt,
                                                  timePrefs: times,
                                                );
                                        },
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () => context.go('/map'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: CoopleColors.text,
                            side: const BorderSide(color: CoopleColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('+ Add a spot from the map'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Alerts only fire when a seat is open for your gender. Max 3 alerts a day.',
                        style: TextStyle(
                          fontSize: 12,
                          color: CoopleColors.muted,
                          height: 1.5,
                        ),
                      ),
                    ],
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

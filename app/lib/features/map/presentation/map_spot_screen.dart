import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../data/discovery_repository.dart';
import 'discovery_controller.dart';

class MapSpotScreen extends ConsumerStatefulWidget {
  const MapSpotScreen({super.key, required this.venueId});

  final int venueId;

  @override
  ConsumerState<MapSpotScreen> createState() => _MapSpotScreenState();
}

class _MapSpotScreenState extends ConsumerState<MapSpotScreen> {
  String _fmt = 'All';

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(spotDetailProvider(widget.venueId));
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: detailAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: CoopleColors.pink),
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(20),
            child: CoopleErrorBanner(message: err.toString()),
          ),
          data: (detail) {
            final filteredMeetups = detail.meetups.where((m) {
              if (_fmt == '1+1') return m.sizePerGender == 1;
              if (_fmt == 'Groups') return m.sizePerGender > 1;
              return true;
            }).toList();

            final grouped = <String, List<SpotMeetup>>{};
            for (final m in filteredMeetups) {
              final day = DateFormat('EEEE').format(m.startsAt);
              (grouped[day] ??= []).add(m);
            }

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
                            Text(
                              'SPOT · ${detail.venue.type.toUpperCase()}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: CoopleColors.peach,
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              detail.venue.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                        Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: CoopleColors.border,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Approved public venue',
                            style: TextStyle(
                              fontSize: 12,
                              color: CoopleColors.muted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            CoopleSelectChip(
                              label: detail.isFollowing
                                  ? '★ Following'
                                  : '☆ Follow spot',
                              pill: true,
                              selected: detail.isFollowing,
                              onTap: () async {
                                await ref
                                    .read(discoveryRepositoryProvider)
                                    .setSpotFollow(
                                      widget.venueId,
                                      !detail.isFollowing,
                                      notify: !detail.isFollowing,
                                    );
                                ref.invalidate(
                                  spotDetailProvider(widget.venueId),
                                );
                              },
                            ),
                            CoopleSelectChip(
                              label: detail.alertsOn
                                  ? 'Alerts on'
                                  : 'Alerts off',
                              pill: true,
                              selected: detail.alertsOn,
                              onTap: () async {
                                await ref
                                    .read(discoveryRepositoryProvider)
                                    .setSpotFollow(
                                      widget.venueId,
                                      true,
                                      notify: !detail.alertsOn,
                                    );
                                ref.invalidate(
                                  spotDetailProvider(widget.venueId),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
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
                                'MEETING SPOTS HERE',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CoopleColors.muted,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                detail.spots.isEmpty
                                    ? 'Confirmed upon joining'
                                    : detail.spots
                                        .map((s) => s.name)
                                        .join(' · '),
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Approved by Coople. Hosts can only pick these.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            for (final f in const ['All', '1+1', 'Groups']) ...[
                              CoopleSelectChip(
                                label: f,
                                pill: true,
                                selected: _fmt == f,
                                onTap: () => setState(() => _fmt = f),
                              ),
                              const SizedBox(width: 6),
                            ],
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (grouped.isEmpty)
                          const Text(
                            'No upcoming meetups here yet.',
                            style: TextStyle(
                              fontSize: 13,
                              color: CoopleColors.muted,
                            ),
                          )
                        else
                          for (final entry in grouped.entries) ...[
                            Text(
                              entry.key.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: CoopleColors.muted,
                                letterSpacing: 0.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (final m in entry.value) ...[
                              _SpotMeetupRow(meetup: m),
                              const SizedBox(height: 8),
                            ],
                            const SizedBox(height: 8),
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
                    label: 'Host a meetup here',
                    onPressed: () => context.push('/create'),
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

class _SpotMeetupRow extends StatelessWidget {
  const _SpotMeetupRow({required this.meetup});

  final SpotMeetup meetup;

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('h:mm').format(meetup.startsAt);
    final amPm = DateFormat('a').format(meetup.startsAt);
    final menText = meetup.menOpen <= 0 ? 'full' : '${meetup.menOpen} open';
    final womenText =
        meetup.womenOpen <= 0 ? 'full' : '${meetup.womenOpen} open';

    return InkWell(
      onTap: () => context.push('/meetup/${meetup.meetupId}'),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: CoopleColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CoopleColors.border),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 54,
              child: Column(
                children: [
                  Text(
                    timeStr,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    amPm,
                    style: const TextStyle(
                      fontSize: 11,
                      color: CoopleColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meetup.vibe,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 4,
                    runSpacing: 2,
                    children: [
                      Text(
                        'Men $menText',
                        style: const TextStyle(
                          fontSize: 12,
                          color: CoopleColors.lavender,
                        ),
                      ),
                      const Text(
                        '·',
                        style: TextStyle(color: CoopleColors.muted),
                      ),
                      Text(
                        'Women $womenText',
                        style: const TextStyle(
                          fontSize: 12,
                          color: CoopleColors.peach,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: CoopleColors.border,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                meetup.sizeLabel,
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

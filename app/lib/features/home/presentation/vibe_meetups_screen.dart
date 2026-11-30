import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_icons.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../data/home_repository.dart';
import '../domain/home_models.dart';

class VibeMeetupsScreen extends ConsumerWidget {
  const VibeMeetupsScreen({super.key, required this.vibeId});

  final int vibeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(_vibeHomeProvider(vibeId));
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: homeAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: CoopleColors.pink),
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CoopleBackButton(
                  size: 44,
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/home'),
                ),
                const SizedBox(height: 16),
                CoopleErrorBanner(message: formatAppError(err)),
              ],
            ),
          ),
          data: (data) {
            final vibe = data.vibeCounts
                .where((v) => v.vibeId == vibeId)
                .firstOrNull;
            final vibeName = vibe?.name ?? 'Meetups';
            final meetups = data.openMeetups;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    children: [
                      CoopleBackButton(
                        size: 44,
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go('/home'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vibeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge,
                            ),
                            const Text(
                              'Open meetups you can join',
                              style: TextStyle(
                                fontSize: 12,
                                color: CoopleColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: meetups.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'No open ${vibeName.toLowerCase()} meetups right now',
                                  style: theme.textTheme.titleMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Start one yourself and pick who joins you.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: CoopleColors.muted,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
                                CooplePrimaryButton(
                                  key: const Key('vibe_host_btn'),
                                  label: 'Host a meetup',
                                  onPressed: () => context.push('/create'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          children: [
                            for (final m in meetups) ...[
                              _VibeMeetupTile(meetup: m),
                              const SizedBox(height: 10),
                            ],
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: CoopleColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: CoopleColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Want a different time or spot?',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Host your own meetup and choose the spot, day, and time.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: CoopleColors.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  CooplePrimaryButton(
                                    key: const Key('vibe_host_btn'),
                                    label: 'Host a meetup',
                                    onPressed: () => context.push('/create'),
                                  ),
                                ],
                              ),
                            ),
                          ],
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

final _vibeHomeProvider =
    FutureProvider.autoDispose.family<HomeDashboardData, int>((ref, vibeId) {
  return ref.watch(homeRepositoryProvider).loadDashboard(vibeId: vibeId);
});

class _VibeMeetupTile extends StatelessWidget {
  const _VibeMeetupTile({required this.meetup});

  final FeedMeetup meetup;

  @override
  Widget build(BuildContext context) {
    final color = CoopleSvgPaths.vibeColor(meetup.vibeIcon);
    final when = DateFormat('EEE d MMM · h:mm a').format(meetup.startsAt);
    final menLabel = meetup.menOpen <= 0 ? 'full' : '${meetup.menOpen} open';
    final womenLabel =
        meetup.womenOpen <= 0 ? 'full' : '${meetup.womenOpen} open';

    return InkWell(
      onTap: () => context.push('/meetup/${meetup.id}'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  meetup.vibe.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: 0.5,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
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
            const SizedBox(height: 6),
            Text(
              when,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              '${meetup.venueName}${meetup.venueArea.isNotEmpty ? ' · ${meetup.venueArea}' : ''}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: CoopleColors.muted),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Flexible(
                  child: Text(
                    'Men $menLabel',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CoopleColors.lavender,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Women $womenLabel',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CoopleColors.peach,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Join →',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: CoopleColors.pink,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

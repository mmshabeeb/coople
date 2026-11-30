import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/coople_theme.dart';
import '../../../core/utils/verify_gate.dart';
import '../../../core/widgets/coople_bottom_nav.dart';
import '../../../core/widgets/coople_icons.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../domain/home_models.dart';
import '../../trust/data/trust_repository.dart';
import 'home_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime? _lastBackAt;

  /// Checks selfie verification, shows gate sheet if not verified.
  /// Returns true if the user may proceed.
  Future<bool> _requireVerified(String action) =>
      requireSelfieVerification(context, ref, action: action);

  @override
  Widget build(BuildContext context) {
    final selectedVibeId = ref.watch(selectedHomeVibeProvider);
    final dashboardAsync = ref.watch(homeDashboardProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastBackAt == null ||
            now.difference(_lastBackAt!) > const Duration(seconds: 2)) {
          _lastBackAt = now;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Press back again to exit'),
                duration: Duration(seconds: 2),
              ),
            );
          return;
        }
        SystemNavigator.pop();
      },
      child: Scaffold(
      body: SafeArea(
        bottom: false,
        child: dashboardAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: CoopleColors.pink),
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CoopleErrorBanner(message: err.toString()),
                const SizedBox(height: 12),
                CooplePrimaryButton(
                  label: 'Retry',
                  onPressed: () => ref.invalidate(homeDashboardProvider),
                ),
              ],
            ),
          ),
          data: (data) => _HomeContent(
            data: data,
            selectedVibeId: selectedVibeId,
            onToggleVibe: (id) =>
                ref.read(selectedHomeVibeProvider.notifier).toggle(id),
            onRefresh: () async => ref.invalidate(homeDashboardProvider),
            onHostTap: () async {
              final ok = await _requireVerified('host a meetup');
              if (ok && context.mounted) context.push('/create');
            },
            onJoinTap: (meetupId) async {
              final ok = await _requireVerified('join a meetup');
              if (ok && context.mounted) context.push('/meetup/$meetupId');
            },
          ),
        ),
      ),
      bottomNavigationBar: const CoopleBottomNav(activeIndex: 0),
    ),
    );
  }
}

class _HomeContent extends ConsumerStatefulWidget {
  const _HomeContent({
    required this.data,
    required this.selectedVibeId,
    required this.onToggleVibe,
    required this.onRefresh,
    required this.onHostTap,
    required this.onJoinTap,
  });

  final HomeDashboardData data;
  final int? selectedVibeId;
  final ValueChanged<int> onToggleVibe;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onHostTap;
  final Future<void> Function(String meetupId) onJoinTap;

  @override
  ConsumerState<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends ConsumerState<_HomeContent> {
  /// Cached verification result — refreshed on every build.
  /// null means not yet loaded.
  bool? _isVerified;

  @override
  void initState() {
    super.initState();
    _loadVerified();
  }

  Future<void> _loadVerified() async {
    final v = await ref.read(trustRepositoryProvider).isVerified();
    if (mounted) setState(() => _isVerified = v);
  }

  HomeDashboardData get data => widget.data;
  int? get selectedVibeId => widget.selectedVibeId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning, ${data.summary.firstName}'
        : (hour < 17
            ? 'Good afternoon, ${data.summary.firstName}'
            : 'Good evening, ${data.summary.firstName}');

    String? selectedVibeName;
    if (selectedVibeId != null) {
      for (final v in data.vibeCounts) {
        if (v.vibeId == selectedVibeId) selectedVibeName = v.name;
      }
    }

    final popularSpots = data.mySpots
        .where((s) => s.meetupsThisWeek >= 3)
        .take(2)
        .toList();

    return RefreshIndicator(
      color: CoopleColors.pink,
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ── Selfie verification banner (shown until verified) ──
          if (_isVerified == false)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: InkWell(
                key: const Key('home_selfie_banner'),
                onTap: () => context.push('/verify/selfie'),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: CoopleColors.selectedBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: CoopleColors.pink),
                  ),
                  child: Row(
                    children: [
                      const Text('🤳', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Complete selfie verification to host or join meetups',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Text(
                        'Start ›',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: CoopleColors.pink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: const TextStyle(
                          fontSize: 13,
                          color: CoopleColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const CoopleWordmark(height: 24),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => context.go('/map'),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: CoopleColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: CoopleColors.border),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CoopleIcon(
                          svgPath: CoopleSvgPaths.pin,
                          size: 13,
                          color: CoopleColors.peach,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Calicut',
                          style: TextStyle(
                            fontSize: 13,
                            color: CoopleColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Semantics(
                  button: true,
                  label: 'Request box, ${data.totalPending} waiting',
                  child: InkWell(
                    key: const Key('home_inbox_bell'),
                    onTap: () => context.push('/inbox'),
                    borderRadius: BorderRadius.circular(999),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: CoopleColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: CoopleColors.border),
                          ),
                          alignment: Alignment.center,
                          child: const CoopleIcon(
                            svgPath: CoopleSvgPaths.bell,
                            size: 18,
                            color: CoopleColors.text,
                          ),
                        ),
                        if (data.totalPending > 0)
                          Positioned(
                            top: -2,
                            right: -2,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 18,
                                minHeight: 18,
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: const BoxDecoration(
                                color: CoopleColors.pink,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${data.totalPending}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: CoopleColors.bg,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // 1. What matters now
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _WhatMattersNowCard(
              data: data,
              onHostTap: widget.onHostTap,
            ),
          ),
          // 2. Needs your answer
          if (data.totalPending > 0) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _NeedsAnswerBanner(data: data),
            ),
          ],
          const SizedBox(height: 20),
          // 3. What's your vibe today?
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "What's your vibe today?",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => context.push('/map/filters'),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: Text(
                      'All',
                      style: TextStyle(fontSize: 13, color: CoopleColors.peach),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: data.vibeCounts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, index) {
                final v = data.vibeCounts[index];
                final selected = selectedVibeId == v.vibeId;
                final dimmed = selectedVibeId != null && !selected;
                final vibeColor = CoopleSvgPaths.vibeColor(v.icon);

                return InkWell(
                  key: Key('home_vibe_${v.vibeId}'),
                  onTap: () => context.push('/vibe/${v.vibeId}'),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? CoopleColors.selectedBg
                          : CoopleColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color:
                            selected ? CoopleColors.pink : CoopleColors.border,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Opacity(
                          opacity: dimmed ? 0.35 : 1,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: vibeColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: CoopleIcon(
                              svgPath: CoopleSvgPaths.vibePath(v.icon),
                              size: 20,
                              color: CoopleColors.bg,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          v.name.split(' ').first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: CoopleColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          v.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            color: CoopleColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          // 4. Seats open for you
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedVibeName == null
                        ? 'Seats open for you'
                        : '$selectedVibeName · seats for you',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => context.go('/map'),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: Text(
                      'Map',
                      style: TextStyle(fontSize: 13, color: CoopleColors.peach),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (data.openMeetups.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                selectedVibeName == null
                    ? 'No meetups with open seats right now. Host one?'
                    : 'No ${selectedVibeName.toLowerCase()} meetups with a seat for you. Host one?',
                style: const TextStyle(fontSize: 13, color: CoopleColors.muted),
              ),
            )
          else
            SizedBox(
              height: 148,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: data.openMeetups.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final m = data.openMeetups[index];
                  return _SeatCard(
                    meetup: m,
                    onTap: () => widget.onJoinTap(m.id),
                  );
                },
              ),
            ),
          const SizedBox(height: 20),
          // 5. Your spots
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Your spots', style: theme.textTheme.titleMedium),
                InkWell(
                  onTap: () => context.push('/map/alerts'),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: Text(
                      'Alerts',
                      style: TextStyle(fontSize: 13, color: CoopleColors.peach),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 98,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: data.mySpots.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                if (index == data.mySpots.length) {
                  return InkWell(
                    onTap: () => context.go('/map'),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 120,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: CoopleColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: CoopleColors.border),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        '+ Add spot',
                        style: TextStyle(
                          fontSize: 13,
                          color: CoopleColors.muted,
                        ),
                      ),
                    ),
                  );
                }
                final spot = data.mySpots[index];
                return InkWell(
                  onTap: () => context.push('/map/spot/${spot.venueId}'),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 156,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: CoopleColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: CoopleColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CoopleIcon(
                          svgPath: CoopleSvgPaths.star,
                          size: 14,
                          color: CoopleColors.peach,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          spot.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          spot.label,
                          style: const TextStyle(
                            fontSize: 12,
                            color: CoopleColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          // 6. Host in one tap
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Host in one tap', style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                _QuickHostCard(
                  color: CoopleColors.vibeCoffee,
                  title: 'Coffee 1+1 · Tomorrow 5:00 PM',
                  subtitle: data.mySpots.isNotEmpty
                      ? 'At your spot ${data.mySpots.first.name} · ready to publish'
                      : 'Pick a spot and publish in seconds',
                  onTap: widget.onHostTap,
                ),
                if (popularSpots.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _QuickHostCard(
                    color: CoopleColors.vibeWalk,
                    title: 'Morning walk 3+3 · Weekend',
                    subtitle:
                        '${popularSpots.first.meetupsThisWeek} meetups planned at ${popularSpots.first.name}',
                    onTap: widget.onHostTap,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          // 7. Your record
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: CoopleColors.surfaceLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: CoopleColors.border),
              ),
              child: Row(
                children: [
                  if (data.summary.isReliable) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: CoopleColors.green,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Reliable',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: CoopleColors.bg,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      '${data.summary.meetupsAttended} meetups · '
                      '${data.summary.noShows} no-shows · hosts see this',
                      style: const TextStyle(
                        fontSize: 13,
                        color: CoopleColors.text,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => context.push('/safety'),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      child: Text(
                        'Record',
                        style: TextStyle(
                          fontSize: 12,
                          color: CoopleColors.peach,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WhatMattersNowCard extends ConsumerWidget {
  const _WhatMattersNowCard({
    required this.data,
    required this.onHostTap,
  });

  final HomeDashboardData data;
  final Future<void> Function() onHostTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = data.summary;
    final theme = Theme.of(context);

    switch (data.cardMode) {
      case HomeCardMode.fresh:
        return Container(
          key: const Key('home_card_fresh'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CoopleColors.selectedBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: CoopleColors.pink),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'No plans yet this week',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${data.openMeetups.length} meetups near you have a seat for you.',
                style: const TextStyle(fontSize: 13, color: CoopleColors.muted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () => context.go('/map'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CoopleColors.pink,
                          foregroundColor: CoopleColors.bg,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Find a seat',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: onHostTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: CoopleColors.text,
                          side: const BorderSide(color: CoopleColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Host one',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

      case HomeCardMode.booked:
        final when = DateFormat('EEE h:mm a').format(s.nextStartsAt!);
        final size = s.nextSizePerGender ?? 1;
        final partnerInitial = (s.nextPartnerName?.isNotEmpty ?? false)
            ? s.nextPartnerName![0].toUpperCase()
            : 'C';
        return InkWell(
          key: const Key('home_card_booked'),
          onTap: () => context.push('/meetup/${s.nextMeetupId}'),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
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
                    const Text(
                      'YOUR NEXT MEETUP',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: CoopleColors.peach,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: CoopleColors.green,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Confirmed',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: CoopleColors.bg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${s.nextVibe ?? 'Meetup'} $size+$size · $when',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (s.nextVenueName != null) s.nextVenueName!,
                    if (s.nextSpotName != null) s.nextSpotName!,
                  ].join(' · '),
                  style: const TextStyle(fontSize: 13, color: CoopleColors.muted),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: const Color(0xFF7A4A5E),
                      child: Text(
                        partnerInitial,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CoopleColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.nextPartnerName != null
                            ? 'With ${s.nextPartnerName}, ${s.nextPartnerAge ?? ''}'
                            : 'Waiting for members to confirm',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    Text(
                      '${s.nextUpdatesCount} updates',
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
        );

      case HomeCardMode.dayOf:
        final diff = s.nextStartsAt!.difference(DateTime.now());
        final mins = diff.inMinutes;
        final countdown = mins <= 0
            ? 'Starting now'
            : (mins < 60
                ? 'Starts in $mins min'
                : 'Starts in ${diff.inHours}h ${mins % 60}m');
        final size = s.nextSizePerGender ?? 1;

        return InkWell(
          key: const Key('home_card_dayof'),
          onTap: () => context.push('/meetup/${s.nextMeetupId}'),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CoopleColors.greenBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CoopleColors.green),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TODAY',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: CoopleColors.green,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      countdown,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: CoopleColors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${s.nextVibe ?? 'Meetup'} $size+$size',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (s.nextVenueName != null) s.nextVenueName!,
                    if (s.nextSpotName != null) s.nextSpotName!,
                  ].join(' · '),
                  style: const TextStyle(
                    fontSize: 13,
                    color: CoopleColors.subtext,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _StatusMiniChip(
                      label: data.readyCheck.locationReady
                          ? 'Location ready'
                          : 'Location off',
                    ),
                    _StatusMiniChip(
                      label: data.readyCheck.bluetoothReady
                          ? 'Bluetooth ready'
                          : 'Bluetooth off',
                    ),
                    _StatusMiniChip(
                      label: data.readyCheck.batteryNote,
                      textColor: CoopleColors.peach,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CooplePrimaryButton(
                  label: "I'm heading there",
                  height: 46,
                  onPressed: () => context.push('/meetup/${s.nextMeetupId}'),
                ),
              ],
            ),
          ),
        );
    }
  }
}

class _StatusMiniChip extends StatelessWidget {
  const _StatusMiniChip({required this.label, this.textColor});

  final String label;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: CoopleColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: CoopleColors.border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: textColor ?? CoopleColors.text,
        ),
      ),
    );
  }
}

class _NeedsAnswerBanner extends StatelessWidget {
  const _NeedsAnswerBanner({required this.data});

  final HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    final parts = <String>[
      if (data.invitesWaiting > 0)
        '${data.invitesWaiting} invite${data.invitesWaiting == 1 ? '' : 's'}',
      if (data.requestsWaiting > 0)
        '${data.requestsWaiting} request${data.requestsWaiting == 1 ? '' : 's'}',
      if (data.depositsWaiting > 0)
        '${data.depositsWaiting} deposit${data.depositsWaiting == 1 ? '' : 's'}',
    ];

    return InkWell(
      onTap: () => context.push('/inbox'),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: CoopleColors.surfaceLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CoopleColors.pink),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: CoopleColors.pink,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Needs your answer: ${parts.join(' · ')}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Text(
              '›',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatCard extends StatelessWidget {
  const _SeatCard({required this.meetup, required this.onTap});

  final FeedMeetup meetup;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = CoopleSvgPaths.vibeColor(meetup.vibeIcon);
    final when = DateFormat('EEE h:mm a').format(meetup.startsAt);
    final openText = meetup.seatOpenForMe
        ? 'Your seat: open'
        : 'Waitlist open';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 230,
        padding: const EdgeInsets.all(12),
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
                Flexible(
                  child: Text(
                    meetup.vibe.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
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
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: CoopleColors.text,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              meetup.venueName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: CoopleColors.muted),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    openText,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CoopleColors.lavender,
                    ),
                  ),
                ),
                const Text(
                  'Request ›',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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

class _QuickHostCard extends StatelessWidget {
  const _QuickHostCard({
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CoopleColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: CoopleColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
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
            const Text(
              '›',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: CoopleColors.pink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

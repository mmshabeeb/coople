import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_bottom_nav.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../data/post_repository.dart';

class MyMeetupsScreen extends ConsumerStatefulWidget {
  const MyMeetupsScreen({super.key});

  @override
  ConsumerState<MyMeetupsScreen> createState() => _MyMeetupsScreenState();
}

class _MyMeetupsScreenState extends ConsumerState<MyMeetupsScreen> {
  static const _tabs = [
    (id: 'upcoming', label: 'Upcoming'),
    (id: 'hosting', label: 'Hosting'),
    (id: 'waitlist', label: 'Waitlist'),
    (id: 'past', label: 'Past'),
  ];

  String _activeTab = 'upcoming';
  List<MyMeetupItem> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await ref.read(postRepositoryProvider).loadMyMeetups();
      if (!mounted) return;
      setState(() {
        _items = rows;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = formatAppError(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _items.where((m) => m.tab == _activeTab).toList();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/home');
      },
      child: Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  CoopleBackButton(
                    size: 44,
                    onPressed: () => context.go('/home'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ACTIVITY',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text('My meetups', style: theme.textTheme.titleLarge),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: CoopleColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    for (final t in _tabs)
                      Expanded(
                        child: InkWell(
                          key: Key('meetups_tab_${t.id}'),
                          onTap: () => setState(() => _activeTab = t.id),
                          borderRadius: BorderRadius.circular(9),
                          child: Container(
                            height: 34,
                            decoration: BoxDecoration(
                              color: _activeTab == t.id
                                  ? CoopleColors.pink
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              t.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _activeTab == t.id
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: _activeTab == t.id
                                    ? CoopleColors.bg
                                    : CoopleColors.subtext,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: CoopleColors.pink),
                    )
                  : _error != null
                      ? Padding(
                          padding: const EdgeInsets.all(20),
                          child: CoopleErrorBanner(message: _error!),
                        )
                      : filtered.isEmpty
                          ? const Center(
                              child: Text(
                                'Nothing here yet.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: CoopleColors.muted,
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              color: CoopleColors.pink,
                              onRefresh: _load,
                              child: ListView(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 8, 20, 24),
                                children: [
                                  for (final m in filtered) ...[
                                    _MeetupCard(item: m),
                                    const SizedBox(height: 12),
                                  ],
                                ],
                              ),
                            ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CoopleBottomNav(activeIndex: 3),
    ),
    );
  }
}

class _MeetupCard extends StatelessWidget {
  const _MeetupCard({required this.item});

  final MyMeetupItem item;

  @override
  Widget build(BuildContext context) {
    final badge = _badgeStyle(item);
    final action = _actionHint(item);
    final when = DateFormat('EEE d MMM · h:mm a').format(item.startsAt.toLocal());

    return InkWell(
      onTap: () {
        if (item.tab == 'past') {
          context.push('/meetup/${item.meetupId}/results');
        } else if (item.isHost) {
          context.push('/meetup/${item.meetupId}/host');
        } else {
          context.push('/meetup/${item.meetupId}');
        }
      },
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.vibe.toUpperCase()} · ${item.sizeLabel}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: CoopleColors.peach,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        when,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.spotName != null
                            ? '${item.venueName} · ${item.spotName}'
                            : item.venueName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: CoopleColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badge.color,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge.label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: CoopleColors.bg,
                    ),
                  ),
                ),
              ],
            ),
            if (action != null) ...[
              const SizedBox(height: 10),
              Text(
                '$action ›',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: CoopleColors.pink,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  ({String label, Color color}) _badgeStyle(MyMeetupItem m) {
    if (m.tab == 'past') {
      return m.matchCount > 0
          ? (label: '${m.matchCount} Coople', color: CoopleColors.pink)
          : (label: 'No match', color: CoopleColors.muted);
    }
    if (m.isHost) {
      return (
        label: '${m.confirmedTotal} of ${m.totalSeats}',
        color: CoopleColors.peach,
      );
    }
    return switch (m.seatState) {
      'approved' => (label: 'Pay deposit', color: CoopleColors.pink),
      'confirmed' => (label: 'Confirmed', color: CoopleColors.green),
      'waitlisted' => (label: 'Waitlist', color: CoopleColors.lavender),
      _ => (label: 'Requested', color: CoopleColors.muted),
    };
  }

  String? _actionHint(MyMeetupItem m) {
    if (m.tab == 'past' && m.matchCount > 0) return 'See results';
    if (m.isHost && m.pendingRequests > 0) {
      return '${m.pendingRequests} request${m.pendingRequests == 1 ? '' : 's'} waiting';
    }
    if (m.seatState == 'approved' && m.payBy != null) {
      final mins = m.payBy!.difference(DateTime.now()).inMinutes.clamp(0, 60);
      return '$mins min left to pay deposit';
    }
    return null;
  }
}

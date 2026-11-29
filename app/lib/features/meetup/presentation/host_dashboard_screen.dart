import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../data/meetup_repository.dart';

class HostDashboardScreen extends ConsumerStatefulWidget {
  const HostDashboardScreen({super.key, required this.meetupId});

  final String meetupId;

  @override
  ConsumerState<HostDashboardScreen> createState() =>
      _HostDashboardScreenState();
}

class _HostDashboardScreenState extends ConsumerState<HostDashboardScreen> {
  MeetupDetail? _detail;
  List<SeatMember> _seats = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;
  String _tabGender = 'man';
  void Function()? _unsub;

  @override
  void initState() {
    super.initState();
    _load();
    _unsub = ref
        .read(meetupRepositoryProvider)
        .subscribeMeetup(widget.meetupId, _load);
  }

  @override
  void dispose() {
    _unsub?.call();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(meetupRepositoryProvider);
      final results = await Future.wait([
        repo.loadMeetupDetail(widget.meetupId),
        repo.loadMeetupSeats(widget.meetupId),
      ]);
      if (!mounted) return;
      setState(() {
        _detail = results[0] as MeetupDetail?;
        _seats = results[1] as List<SeatMember>;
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

  Future<void> _decide(SeatMember seat, bool approve) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(meetupRepositoryProvider)
          .hostDecideSeat(seat.seatId, approve);
      setState(() {
        _notice = approve
            ? 'Accepted ${seat.name}. They have 15 minutes to pay the deposit.'
            : 'Declined. They are not told who declined.';
      });
      await _load();
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shrink(int newSize) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(meetupRepositoryProvider)
          .shrinkMeetup(widget.meetupId, newSize);
      setState(() {
        _notice = 'Shrunk to $newSize+$newSize.';
      });
      await _load();
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(meetupRepositoryProvider).cancelMeetup(widget.meetupId);
      if (mounted) context.go('/home');
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: CoopleColors.pink),
        ),
      );
    }

    final d = _detail;
    if (d == null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: CoopleErrorBanner(message: _error ?? 'Meetup not found'),
          ),
        ),
      );
    }

    final cutoffStr = DateFormat('h:mm a EEE').format(d.cutoffAt);
    final whenStr = DateFormat('EEE, h:mm a').format(d.startsAt);
    final requests = _seats.where((s) => s.state == 'requested').toList();
    final filteredRequests = d.isOneOnOne
        ? requests
        : requests.where((s) => s.gender == _tabGender).toList();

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
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HOSTING · ${d.vibe.toUpperCase()} · ${d.sizeLabel}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          d.isOneOnOne
                              ? 'Pick who joins you'
                              : 'Your ${d.sizeLabel} ${d.vibe.toLowerCase()}',
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  if (_error != null) ...[
                    CoopleErrorBanner(message: _error!),
                    const SizedBox(height: 12),
                  ],
                  if (_notice != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: CoopleColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: CoopleColors.green),
                      ),
                      child: Text(
                        _notice!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: CoopleColors.green,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: CoopleColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: CoopleColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                whenStr,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${d.venueName}${d.spotName != null ? ' · ${d.spotName}' : ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              d.isOneOnOne ? 'OTHER SEAT' : 'STATUS',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: CoopleColors.peach,
                              ),
                            ),
                            Text(
                              d.status == 'full' ? 'Full' : 'Open',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (d.status != 'full') ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: CoopleColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: CoopleColors.peach),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.isOneOnOne
                                ? 'Fill the seat by $cutoffStr (3 hours before). If still empty, the meetup cancels with no penalty.'
                                : 'Cut-off at $cutoffStr · ${d.menOpen} men / ${d.womenOpen} women seats open.',
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              if (!d.isOneOnOne && d.sizePerGender > 1) ...[
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: _busy
                                        ? null
                                        : () => _shrink(d.sizePerGender - 1),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 44),
                                      foregroundColor: CoopleColors.text,
                                      side: const BorderSide(
                                        color: CoopleColors.border,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      'Shrink to ${d.sizePerGender - 1}+${d.sizePerGender - 1}',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _busy ? null : _cancel,
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 44),
                                    foregroundColor: CoopleColors.text,
                                    side: const BorderSide(
                                      color: CoopleColors.border,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Cancel meetup'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (d.isOneOnOne) ...[
                    InkWell(
                      key: const Key('host_find_coople_card'),
                      onTap: () =>
                          context.push('/meetup/${widget.meetupId}/find'),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: CoopleColors.selectedBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: CoopleColors.pink),
                        ),
                        child: const Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Find your Coople',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Invite up to 3 people who fit this meetup',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: CoopleColors.subtext,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '›',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ] else ...[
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'MEN · ${d.menConfirmed} OF ${d.sizePerGender}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CoopleColors.lavender,
                                ),
                              ),
                              Text(
                                'Waitlist ${d.menWaitlisted}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.muted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _SeatRowDots(
                            total: d.sizePerGender,
                            filled: d.menConfirmed,
                            color: CoopleColors.lavender,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'WOMEN · ${d.womenConfirmed} OF ${d.sizePerGender}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CoopleColors.peach,
                                ),
                              ),
                              Text(
                                'Waitlist ${d.womenWaitlisted}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.muted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _SeatRowDots(
                            total: d.sizePerGender,
                            filled: d.womenConfirmed,
                            color: CoopleColors.peach,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CoopleSelectChip(
                          label: 'Men requests',
                          pill: true,
                          selected: _tabGender == 'man',
                          onTap: () => setState(() => _tabGender = 'man'),
                        ),
                        const SizedBox(width: 8),
                        CoopleSelectChip(
                          label: 'Women requests',
                          pill: true,
                          selected: _tabGender == 'woman',
                          onTap: () => setState(() => _tabGender = 'woman'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Requests', style: theme.textTheme.titleMedium),
                      Text(
                        '${filteredRequests.length} waiting',
                        style: const TextStyle(
                          fontSize: 12,
                          color: CoopleColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (filteredRequests.isEmpty)
                    const Text(
                      'No pending requests right now.',
                      style: TextStyle(fontSize: 13, color: CoopleColors.muted),
                    )
                  else
                    for (final req in filteredRequests) ...[
                      _RequestCard(
                        seat: req,
                        busy: _busy,
                        onAccept: () => _decide(req, true),
                        onDecline: () => _decide(req, false),
                      ),
                      const SizedBox(height: 10),
                    ],
                  const SizedBox(height: 12),
                  const Text(
                    'You only see masked names, age, vibes and track record. Photos show at the venue. No chat before meeting.',
                    style: TextStyle(
                      fontSize: 12,
                      color: CoopleColors.muted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () =>
                          context.push('/meetup/${widget.meetupId}'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CoopleColors.text,
                        side: const BorderSide(color: CoopleColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Open meetup & preset updates'),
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

class _SeatRowDots extends StatelessWidget {
  const _SeatRowDots({
    required this.total,
    required this.filled,
    required this.color,
  });

  final int total;
  final int filled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(total, (i) {
        final isConfirmed = i < filled;
        return Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isConfirmed ? color : Colors.transparent,
            shape: BoxShape.circle,
            border: isConfirmed ? null : Border.all(color: color, width: 2),
          ),
        );
      }),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.seat,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
  });

  final SeatMember seat;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final initial = seat.name.isNotEmpty ? seat.name[0].toUpperCase() : '?';
    return Container(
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
              CircleAvatar(
                radius: 22,
                backgroundColor: seat.gender == 'woman'
                    ? const Color(0xFF7A4A5E)
                    : const Color(0xFF5B4478),
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: CoopleColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${seat.name}, ${seat.age}${seat.verified ? ' · Verified' : ''}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${seat.meetupsAttended} meetups · ${seat.noShows} no-shows'
                      '${seat.hostScore != null ? ' · ${seat.hostScore} host score' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: CoopleColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (seat.sharedVibes.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final v in seat.sharedVibes)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: CoopleColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(v, style: const TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : onDecline,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    foregroundColor: CoopleColors.text,
                    side: const BorderSide(color: CoopleColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: busy ? null : onAccept,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    backgroundColor: CoopleColors.pink,
                    foregroundColor: CoopleColors.bg,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Accept',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

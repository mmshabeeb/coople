import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../data/meetup_repository.dart';

class OneFindScreen extends ConsumerStatefulWidget {
  const OneFindScreen({super.key, required this.meetupId});

  final String meetupId;

  @override
  ConsumerState<OneFindScreen> createState() => _OneFindScreenState();
}

class _OneFindScreenState extends ConsumerState<OneFindScreen> {
  String _sort = 'Best fit';
  bool _loading = true;
  bool _busy = false;
  String? _error;
  List<FindCoopleCandidate> _candidates = const [];
  InviteQuotaStatus _quota = InviteQuotaStatus.fromMap(const {});

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(meetupRepositoryProvider);
      final results = await Future.wait([
        repo.findCoople(widget.meetupId),
        repo.inviteQuotaStatus(widget.meetupId),
      ]);
      if (!mounted) return;
      setState(() {
        _candidates = results[0] as List<FindCoopleCandidate>;
        _quota = results[1] as InviteQuotaStatus;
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

  Future<void> _invite(FindCoopleCandidate c) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(meetupRepositoryProvider)
          .sendInvite(widget.meetupId, c.userId);
      await _load();
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var shown = List<FindCoopleCandidate>.from(_candidates);
    if (_sort == 'Follows this spot') {
      shown = shown.where((c) => c.likesThisSpot).toList();
    } else if (_sort == 'Free then') {
      shown = shown.where((c) => c.freeThen).toList();
    } else if (_sort == 'Shared interests') {
      shown.sort((a, b) => b.sharedInterests.compareTo(a.sharedInterests));
    }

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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '1+1 HOST INVITES',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          'Find your Coople',
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: CoopleColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: CoopleColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Open invites ${_quota.openForMeetup} of ${_quota.maxForMeetup}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_quota.leftToday} left today',
                          style: const TextStyle(
                            fontSize: 12,
                            color: CoopleColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final s in const [
                          'Best fit',
                          'Follows this spot',
                          'Free then',
                          'Shared interests',
                        ]) ...[
                          CoopleSelectChip(
                            label: s,
                            pill: true,
                            selected: _sort == s,
                            onTap: () => setState(() => _sort = s),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: CoopleColors.pink),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      children: [
                        if (_quota.blockReason != null) ...[
                          CoopleErrorBanner(message: _quota.blockReason!),
                          const SizedBox(height: 12),
                        ],
                        if (_error != null) ...[
                          CoopleErrorBanner(message: _error!),
                          const SizedBox(height: 12),
                        ],
                        for (final c in shown) ...[
                          _CandidateCard(
                            candidate: c,
                            canInvite: c.alreadyInvited == null &&
                                _quota.openForMeetup < _quota.maxForMeetup &&
                                _quota.blockReason == null &&
                                !_busy,
                            onInvite: () => _invite(c),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (_quota.openForMeetup >= _quota.maxForMeetup) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: CoopleColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: CoopleColors.peach),
                            ),
                            child: Text(
                              '${_quota.maxForMeetup} invites are open. Wait for answers or cancel one in Request box to invite someone else.',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        const Text(
                          'Only people who switched on Open to invites appear. No photos, masked names. Invites carry no message. If someone declines you will see "Not available".',
                          style: TextStyle(
                            fontSize: 12,
                            color: CoopleColors.muted,
                            height: 1.5,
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

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({
    required this.candidate,
    required this.canInvite,
    required this.onInvite,
  });

  final FindCoopleCandidate candidate;
  final bool canInvite;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final c = candidate;
    final initial = c.name.isNotEmpty ? c.name[0].toUpperCase() : '?';
    final status = c.alreadyInvited;
    final declined = status == 'declined';
    final pending = status == 'pending';

    return Opacity(
      opacity: declined ? 0.55 : 1,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CoopleColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: pending ? CoopleColors.green : CoopleColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF7A4A5E),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 16,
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
                        '${c.name}, ${c.age}${c.verified ? ' · Verified' : ''}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${c.meetupsAttended} meetups · ${c.noShows} no-shows',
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
                      '${c.fitScore}%',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: CoopleColors.peach,
                      ),
                    ),
                    const Text(
                      'fit',
                      style: TextStyle(
                        fontSize: 10,
                        color: CoopleColors.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (c.likesThisSpot)
                  _TagPill(
                    label: '★ Follows this spot',
                    bg: CoopleColors.border,
                    fg: CoopleColors.peach,
                  ),
                if (c.freeThen)
                  const _TagPill(
                    label: 'Free then',
                    bg: CoopleColors.greenBg,
                    fg: CoopleColors.green,
                  ),
                for (final v in c.sharedVibes)
                  _TagPill(
                    label: v,
                    bg: CoopleColors.border,
                    fg: CoopleColors.text,
                  ),
                _TagPill(
                  label:
                      '${c.sharedInterests} shared interest${c.sharedInterests == 1 ? '' : 's'}',
                  bg: CoopleColors.surfaceLow,
                  fg: CoopleColors.muted,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    declined
                        ? 'Not available'
                        : pending
                            ? 'Invited · waiting'
                            : (status ?? ''),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: declined ? CoopleColors.muted : CoopleColors.green,
                    ),
                  ),
                ),
                if (status == null)
                  CoopleSelectChip(
                    key: Key('invite_btn_${c.userId}'),
                    label: 'Invite',
                    pill: true,
                    selected: true,
                    onTap: canInvite ? onInvite : () {},
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, color: fg),
      ),
    );
  }
}

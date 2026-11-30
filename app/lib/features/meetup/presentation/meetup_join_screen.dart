import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/utils/verify_gate.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../../trust/data/trust_repository.dart';
import '../data/meetup_repository.dart';

class MeetupJoinScreen extends ConsumerStatefulWidget {
  const MeetupJoinScreen({super.key, required this.meetupId});

  final String meetupId;

  @override
  ConsumerState<MeetupJoinScreen> createState() => _MeetupJoinScreenState();
}

class _MeetupJoinScreenState extends ConsumerState<MeetupJoinScreen> {
  MeetupDetail? _detail;
  List<SeatMember> _seats = const [];
  List<PresetMessage> _presets = const [];
  List<MeetupUpdate> _updates = const [];
  bool _loading = true;
  bool _busy = false;
  bool _showSend = false;
  String? _error;
  String? _statusMsg;
  void Function()? _unsubMeetup;
  void Function()? _unsubUpdates;

  @override
  void initState() {
    super.initState();
    _load();
    final repo = ref.read(meetupRepositoryProvider);
    _unsubMeetup = repo.subscribeMeetup(widget.meetupId, _load);
    _unsubUpdates = repo.subscribeUpdates(widget.meetupId, _load);
  }

  @override
  void dispose() {
    _unsubMeetup?.call();
    _unsubUpdates?.call();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(meetupRepositoryProvider);
      final results = await Future.wait([
        repo.loadMeetupDetail(widget.meetupId),
        repo.loadMeetupSeats(widget.meetupId),
        repo.loadPresets(),
        repo.loadUpdates(widget.meetupId),
      ]);
      if (!mounted) return;
      setState(() {
        _detail = results[0] as MeetupDetail?;
        _seats = results[1] as List<SeatMember>;
        _presets = results[2] as List<PresetMessage>;
        _updates = results[3] as List<MeetupUpdate>;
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

  Future<void> _requestSeat() async {
    // Gate: must be selfie-verified first.
    final allowed = await requireSelfieVerification(
      context,
      ref,
      action: 'join a meetup',
    );
    if (!allowed) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final seatState = await ref
          .read(meetupRepositoryProvider)
          .requestSeat(widget.meetupId);
      setState(() {
        _statusMsg = switch (seatState) {
          'approved' => 'Accepted! Pay the refundable deposit within 15 min.',
          'waitlisted' => 'You are on the waitlist.',
          _ => 'Request sent. The host will confirm soon.',
        };
      });
      await _load();
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancelMySeat() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final outcome = await ref
          .read(meetupRepositoryProvider)
          .cancelMySeat(widget.meetupId);
      setState(() {
        _statusMsg = outcome == 'deposit_kept'
            ? 'Seat cancelled (under 12 hours: deposit kept + 1 strike).'
            : 'Seat cancelled.';
      });
      await _load();
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendPreset(String code, {String? replyTo}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(meetupRepositoryProvider)
          .sendUpdate(widget.meetupId, code, replyTo: replyTo);
      setState(() => _showSend = false);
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

    final whenStr = DateFormat('EEE, h:mm a').format(d.startsAt);
    final menRoster =
        _seats.where((s) => s.gender == 'man' && s.state == 'confirmed').toList();
    final womenRoster = _seats
        .where((s) => s.gender == 'woman' && s.state == 'confirmed')
        .toList();

    final topLevelPresets = _presets
        .where((p) => !p.replyOnly && (!p.hostOnly || d.isHost))
        .toList();
    final lastUpdate = _updates.isNotEmpty ? _updates.last : null;
    final allowedReplies = lastUpdate == null
        ? const <PresetMessage>[]
        : _presets
            .where((p) => lastUpdate.replyCodes.contains(p.code))
            .toList();

    final isMyGenderFull = d.myGender == 'man' ? d.menOpen <= 0 : d.womenOpen <= 0;
    final myState = d.mySeatState;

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
                          '${d.vibe.toUpperCase()} · ${d.sizeLabel} · $whenStr',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          d.venueName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  if (d.isHost)
                    TextButton(
                      onPressed: () =>
                          context.push('/meetup/${widget.meetupId}/host'),
                      child: const Text('Host'),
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
                  if (_statusMsg != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: CoopleColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: CoopleColors.green),
                      ),
                      child: Text(
                        _statusMsg!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: CoopleColors.green,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: _InfoTile(
                          kicker: 'WHERE',
                          title: d.venueArea,
                          subtitle: d.spotName ?? 'Approved public spot',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _InfoTile(
                          kicker: 'TALK TIMER',
                          title: '${d.talkMinutes} minutes',
                          subtitle: 'then Connect or Pass',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (myState != null && !d.isHost) ...[
                    _SeatTimelineCard(
                      state: myState,
                      depositInr: d.depositInr,
                      sizeLabel: d.sizeLabel,
                    ),
                    const SizedBox(height: 14),
                  ],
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
                              "Who's going",
                              style: theme.textTheme.titleMedium,
                            ),
                            const Text(
                              'Names masked · no photos yet',
                              style: TextStyle(
                                fontSize: 11,
                                color: CoopleColors.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'MEN · ${d.menOpen <= 0 ? 'FULL' : '${d.menOpen} OF ${d.sizePerGender} OPEN'}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.lavender,
                          ),
                        ),
                        const SizedBox(height: 6),
                        for (final m in menRoster)
                          _MaskedMemberRow(member: m, isWoman: false),
                        for (var i = 0;
                            i < (d.sizePerGender - menRoster.length).clamp(0, 10);
                            i++)
                          const _OpenSeatRow(color: CoopleColors.lavender),
                        const SizedBox(height: 12),
                        Text(
                          'WOMEN · ${d.womenOpen <= 0 ? 'FULL' : '${d.womenOpen} OF ${d.sizePerGender} OPEN'}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                          ),
                        ),
                        const SizedBox(height: 6),
                        for (final w in womenRoster)
                          _MaskedMemberRow(member: w, isWoman: true),
                        for (var i = 0;
                            i < (d.sizePerGender - womenRoster.length).clamp(0, 10);
                            i++)
                          const _OpenSeatRow(color: CoopleColors.peach),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: CoopleColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: CoopleColors.border),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: const Color(0xFF7A4A5E),
                          child: Text(
                            d.hostName[0].toUpperCase(),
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
                                '${d.hostName}, ${d.hostAge} · Host',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${d.hostVerified ? 'ID verified · ' : ''}'
                                '${d.hostScore ?? 'New'} host score · ${d.hostNoShows} no-shows',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (d.note != null && d.note!.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: CoopleColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: CoopleColors.border),
                      ),
                      child: Text(
                        '"${d.note!}"',
                        style: const TextStyle(
                          fontSize: 14,
                          color: CoopleColors.subtext,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  // Preset updates panel (no free-text typing!)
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
                            Text('Updates', style: theme.textTheme.titleMedium),
                            const Text(
                              'Preset only · no typing',
                              style: TextStyle(
                                fontSize: 11,
                                color: CoopleColors.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_updates.isEmpty)
                          const Text(
                            'No updates yet.',
                            style: TextStyle(
                              fontSize: 13,
                              color: CoopleColors.muted,
                            ),
                          )
                        else
                          for (final u in _updates) ...[
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(fontSize: 14),
                                  children: [
                                    TextSpan(
                                      text:
                                          '${u.senderName}${u.isHost ? ' (host)' : ''} ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: u.isHost
                                            ? CoopleColors.peach
                                            : CoopleColors.lavender,
                                      ),
                                    ),
                                    TextSpan(
                                      text: u.text,
                                      style: const TextStyle(
                                        color: CoopleColors.subtext,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        if (allowedReplies.isNotEmpty && lastUpdate != null) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final r in allowedReplies)
                                CoopleSelectChip(
                                  label: r.text,
                                  pill: true,
                                  selected: false,
                                  onTap: () => _sendPreset(
                                    r.code,
                                    replyTo: lastUpdate.id,
                                  ),
                                ),
                            ],
                          ),
                        ],
                        if (myState == 'confirmed' || d.isHost) ...[
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: () =>
                                setState(() => _showSend = !_showSend),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 44),
                              foregroundColor: CoopleColors.peach,
                              side: const BorderSide(color: CoopleColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              _showSend ? 'Close' : '+ Send an update',
                            ),
                          ),
                          if (_showSend) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final p in topLevelPresets)
                                  CoopleSelectChip(
                                    label: p.text,
                                    pill: true,
                                    selected: false,
                                    onTap: () => _sendPreset(p.code),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!d.isHost)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
                decoration: const BoxDecoration(
                  color: CoopleColors.surfaceLow,
                  border: Border(top: BorderSide(color: CoopleColors.border)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (myState == null)
                      CooplePrimaryButton(
                        key: const Key('join_request_btn'),
                        label: isMyGenderFull
                            ? "Join the ${d.myGender}'s waitlist"
                            : "Request a ${d.myGender}'s seat",
                        loading: _busy,
                        onPressed: _requestSeat,
                      )
                    else if (myState == 'approved') ...[
                      CooplePrimaryButton(
                        key: const Key('pay_deposit_btn'),
                        label: 'Pay [₹${d.depositInr}] deposit and confirm',
                        loading: _busy,
                        onPressed: d.mySeatId == null
                            ? null
                            : () async {
                                setState(() {
                                  _busy = true;
                                  _error = null;
                                });
                                try {
                                  final order = await ref
                                      .read(trustRepositoryProvider)
                                      .createDepositOrder(d.mySeatId!);
                                  if (!mounted) return;
                                  setState(() {
                                    _statusMsg =
                                        'Razorpay order ${order.orderId} ready (₹${order.amountInr}). Webhook confirms seat under lock.';
                                  });
                                } catch (e) {
                                  setState(() => _error = formatAppError(e));
                                } finally {
                                  if (mounted) setState(() => _busy = false);
                                }
                              },
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _busy ? null : _cancelMySeat,
                        child: const Text('Cancel my seat'),
                      ),
                    ] else if (myState == 'confirmed') ...[
                      CooplePrimaryButton(
                        label: 'Go to meetup day',
                        onPressed: () =>
                            context.push('/meetup/${widget.meetupId}/dayof'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _busy ? null : _cancelMySeat,
                        child: const Text('Cancel my seat'),
                      ),
                    ] else ...[
                      OutlinedButton(
                        onPressed: _busy ? null : _cancelMySeat,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          foregroundColor: CoopleColors.text,
                          side: const BorderSide(color: CoopleColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          myState == 'waitlisted'
                              ? 'Leave waitlist'
                              : 'Cancel request',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.kicker,
    required this.title,
    required this.subtitle,
  });

  final String kicker;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CoopleColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CoopleColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            kicker,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: CoopleColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: CoopleColors.muted),
          ),
        ],
      ),
    );
  }
}

class _SeatTimelineCard extends StatelessWidget {
  const _SeatTimelineCard({
    required this.state,
    required this.depositInr,
    required this.sizeLabel,
  });

  final String state;
  final int depositInr;
  final String sizeLabel;

  @override
  Widget build(BuildContext context) {
    final approvedOrDone = state == 'approved' || state == 'confirmed';
    final confirmed = state == 'confirmed';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CoopleColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CoopleColors.pink),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PROGRESS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: CoopleColors.muted,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          _StepLine(
            title: state == 'waitlisted' ? 'On waitlist' : 'Request sent',
            done: true,
          ),
          _StepLine(
            title: 'Host accepted you',
            done: approvedOrDone,
          ),
          _StepLine(
            title: confirmed
                ? 'Deposit paid · seat confirmed ($sizeLabel)'
                : 'Pay refundable [₹$depositInr] deposit within 15 min',
            done: confirmed,
          ),
        ],
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.title, required this.done});

  final String title;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: done ? CoopleColors.green : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: done ? CoopleColors.green : CoopleColors.border,
                width: 2,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: done ? CoopleColors.text : CoopleColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MaskedMemberRow extends StatelessWidget {
  const _MaskedMemberRow({required this.member, required this.isWoman});

  final SeatMember member;
  final bool isWoman;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: isWoman
                ? const Color(0xFF7A4A5E)
                : const Color(0xFF5B4478),
            child: Text(
              member.name[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: CoopleColors.text,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${member.name}, ${member.age}${member.isHost ? ' · host' : ''}',
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            '${member.meetupsAttended} meetups',
            style: const TextStyle(fontSize: 12, color: CoopleColors.muted),
          ),
        ],
      ),
    );
  }
}

class _OpenSeatRow extends StatelessWidget {
  const _OpenSeatRow({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Open seat',
            style: TextStyle(fontSize: 14, color: CoopleColors.muted),
          ),
        ],
      ),
    );
  }
}

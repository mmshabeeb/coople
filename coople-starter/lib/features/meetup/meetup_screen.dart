import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/theme.dart';
import '../../app/ui.dart';
import '../../data/models.dart';
import '../../data/repo.dart';

/// Meetup details, seat request, and preset updates (no typing before meeting).
class MeetupScreen extends ConsumerStatefulWidget {
  const MeetupScreen({super.key, required this.meetupId});
  final String meetupId;
  @override
  ConsumerState<MeetupScreen> createState() => _MeetupScreenState();
}

class _MeetupScreenState extends ConsumerState<MeetupScreen> {
  Map<String, dynamic>? meetup;
  Map<String, dynamic>? mySeat;
  List<MeetupUpdate> updates = [];
  Map<String, PresetMessage> presets = {};
  RealtimeChannel? _channel;
  bool busy = false;

  CoopleRepo get repo => ref.read(repoProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    if (_channel != null) repo.db.removeChannel(_channel!);
    super.dispose();
  }

  Future<void> _load() async {
    final m = await repo.db.from('meetups').select('*, vibes(name), venues(name, area), venue_spots(name)')
        .eq('id', widget.meetupId).single();
    final s = await repo.db.from('seats').select().eq('meetup_id', widget.meetupId).eq('user_id', repo.uid!).maybeSingle();
    final p = await repo.presets();
    setState(() {
      meetup = m;
      mySeat = s;
      presets = {for (final x in p) x.code: x};
    });
    if (s?['state'] == 'confirmed') {
      await _loadUpdates();
      _channel ??= repo.onUpdates(widget.meetupId, _loadUpdates);
    }
  }

  Future<void> _loadUpdates() async {
    final u = await repo.updates(widget.meetupId);
    if (mounted) setState(() => updates = u);
  }

  Future<void> _run(Future<void> Function() f) async {
    setState(() => busy = true);
    try {
      await f();
      await _load();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _openPresetSheet({MeetupUpdate? replyTo}) {
    final isHost = mySeat?['is_host'] == true;
    final options = replyTo != null
        ? replyTo.replyCodes.map((c) => presets[c]).whereType<PresetMessage>().toList()
        : presets.values.where((p) => !p.replyOnly && (!p.hostOnly || isHost)).toList();
    showModalBottomSheet(
      context: context, backgroundColor: C.bg,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(replyTo == null ? 'Send an update' : 'Reply to "${replyTo.text}"',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('Preset messages only. Everyone in the meetup sees them.', style: TextStyle(color: C.muted, fontSize: 12)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in options)
                ActionChip(label: Text(p.text), onPressed: () {
                  Navigator.pop(context);
                  _run(() => repo.sendUpdate(widget.meetupId, p.code, replyTo: replyTo?.id));
                }),
            ]),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = meetup;
    if (m == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final starts = DateTime.parse(m['starts_at'] as String).toLocal();
    final state = mySeat?['state'] as String?;
    final confirmed = state == 'confirmed';
    final nearStart = DateTime.now().isAfter(starts.subtract(const Duration(minutes: 30)));

    return Scaffold(
      appBar: AppBar(title: Text('${m['vibes']['name']} · ${m['size_per_gender']}+${m['size_per_gender']}')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(m['venues']['name'] as String, style: Theme.of(context).textTheme.headlineMedium),
        Text('${m['venues']['area']} · ${m['venue_spots']?['name'] ?? 'Meeting spot shared later'}',
            style: const TextStyle(color: C.muted)),
        const SizedBox(height: 4),
        Text(MaterialLocalizations.of(context).formatFullDate(starts) +
            ', ${TimeOfDay.fromDateTime(starts).format(context)}'),
        if (m['note'] != null) ...[
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(14), child: Text('"${m['note']}"'))),
        ],
        const SizedBox(height: 16),
        const Text('Faces show when you both reach the venue. Names stay masked until you both connect.',
            style: TextStyle(color: C.muted, fontSize: 12)),
        if (confirmed) ...[
          const SizedBox(height: 20),
          Row(children: [
            Text('Updates', style: Theme.of(context).textTheme.titleLarge),
            const Spacer(),
            const Text('Preset only · no typing', style: TextStyle(color: C.muted, fontSize: 11)),
          ]),
          for (final u in updates)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text.rich(TextSpan(children: [
                TextSpan(text: '${u.senderName}${u.isHost ? ' (host)' : ''}  ',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: C.peach)),
                TextSpan(text: u.text),
              ])),
              trailing: u.replyCodes.isEmpty ? null : TextButton(onPressed: () => _openPresetSheet(replyTo: u), child: const Text('Reply')),
            ),
          OutlinedButton(onPressed: busy ? null : _openPresetSheet, child: const Text('+ Send an update')),
        ],
        const SizedBox(height: 24),
        const Text('Refundable deposit [₹99]. Cancel 12+ hours before for a full refund. Late cancel or no-show keeps the deposit and adds a strike.',
            style: TextStyle(color: C.muted, fontSize: 12)),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: switch (state) {
            null => FilledButton(onPressed: busy ? null : () => _run(() => repo.requestSeat(widget.meetupId)), child: const Text('Request a seat')),
            'requested' => const _Status('Request sent. The host will confirm soon.'),
            // TODO: Razorpay checkout; its webhook (service role) calls confirm_seat()
            'approved' => FilledButton(onPressed: null, child: const Text('Pay deposit to confirm (15 min)')),
            'waitlisted' => const _Status("You're on the waitlist. We'll tell you if a seat opens."),
            'confirmed' => nearStart
                ? FilledButton(onPressed: () => context.push('/meetup/${widget.meetupId}/live'), child: const Text('Find my group'))
                : OutlinedButton(onPressed: busy ? null : () => _run(() => repo.cancelMySeat(widget.meetupId)), child: const Text('Cancel my seat')),
            _ => _Status('Seat: $state'),
          },
        ),
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status(this.text);
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, textAlign: TextAlign.center, style: const TextStyle(color: C.green, fontWeight: FontWeight.w600));
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/config/app_config.dart';
import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../../meetup/data/meetup_repository.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  int _tab = 0;
  bool _loading = true;
  bool _busy = false;
  String? _error;
  List<RequestBoxItem> _items = const [];
  void Function()? _unsub;

  @override
  void initState() {
    super.initState();
    _load();
    _unsub = ref.read(meetupRepositoryProvider).subscribeRequestBox(_load);
  }

  @override
  void dispose() {
    _unsub?.call();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final items =
          await ref.read(meetupRepositoryProvider).loadRequestBox();
      if (!mounted) return;
      setState(() {
        _items = items;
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

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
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
    final repo = ref.read(meetupRepositoryProvider);

    final invites = _items
        .where((i) => i.kind == 'invite_received' || i.kind == 'pay_deposit')
        .toList();
    final requests =
        _items.where((i) => i.kind == 'request_received').toList();
    final sent = _items.where((i) => i.kind == 'invite_sent').toList();

    final tabs = [
      ('Invites', invites.where((i) => i.status == 'pending' || i.kind == 'pay_deposit').length),
      ('Requests', requests.length),
      ('Sent', 0),
      ('Updates', 0),
    ];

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
                        const Text(
                          'EVERYTHING WAITING FOR YOU',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text('Request box', style: theme.textTheme.titleLarge),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: CoopleColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < tabs.length; i++)
                      Expanded(
                        child: InkWell(
                          key: Key('inbox_tab_$i'),
                          onTap: () => setState(() => _tab = i),
                          borderRadius: BorderRadius.circular(9),
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: _tab == i
                                  ? CoopleColors.pink
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              tabs[i].$2 > 0
                                  ? '${tabs[i].$1} (${tabs[i].$2})'
                                  : tabs[i].$1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _tab == i
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: _tab == i
                                    ? CoopleColors.bg
                                    : CoopleColors.text,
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
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: [
                        if (_error != null) ...[
                          CoopleErrorBanner(message: _error!),
                          const SizedBox(height: 12),
                        ],
                        if (_tab == 0) ...[
                          if (invites.isEmpty)
                            const Text(
                              'No invites or deposits waiting.',
                              style: TextStyle(color: CoopleColors.muted),
                            )
                          else
                            for (final item in invites) ...[
                              _InviteCard(
                                item: item,
                                busy: _busy,
                                onAccept: () => _runAction(
                                  () => repo.respondInvite(item.itemId, true),
                                ),
                                onDecline: () => _runAction(
                                  () => repo.respondInvite(item.itemId, false),
                                ),
                                onPay: () =>
                                    context.push('/meetup/${item.meetupId}'),
                              ),
                              const SizedBox(height: 12),
                            ],
                          const Text(
                            'Declining is private: the host only sees "Not available". Turn invites off any time in Safety centre.',
                            style: TextStyle(
                              fontSize: 12,
                              color: CoopleColors.muted,
                              height: 1.5,
                            ),
                          ),
                        ] else if (_tab == 1) ...[
                          if (requests.isEmpty)
                            const Text(
                              'No seat requests waiting for your decision.',
                              style: TextStyle(color: CoopleColors.muted),
                            )
                          else
                            for (final item in requests) ...[
                              _InboxRequestCard(
                                item: item,
                                busy: _busy,
                                onAccept: () => _runAction(
                                  () => repo.hostDecideSeat(item.itemId, true),
                                ),
                                onDecline: () => _runAction(
                                  () => repo.hostDecideSeat(item.itemId, false),
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                        ] else if (_tab == 2) ...[
                          if (sent.isEmpty)
                            const Text(
                              'No invites sent yet.',
                              style: TextStyle(color: CoopleColors.muted),
                            )
                          else
                            for (final item in sent) ...[
                              _SentInviteCard(
                                item: item,
                                busy: _busy,
                                onCancel: () => _runAction(
                                  () => repo.cancelInvite(item.itemId),
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                        ] else ...[
                          const Text(
                            'Arrival alerts, spot alerts, results, and cut-off warnings appear here.',
                            style: TextStyle(
                              fontSize: 13,
                              color: CoopleColors.muted,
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

class _InviteCard extends StatelessWidget {
  const _InviteCard({
    required this.item,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
    required this.onPay,
  });

  final RequestBoxItem item;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final when = DateFormat('EEE h:mm a').format(item.startsAt);
    final isPaying = item.kind == 'pay_deposit';
    final isPending = item.kind == 'invite_received' && item.status == 'pending';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CoopleColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPaying ? CoopleColors.pink : CoopleColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${item.vibe.toUpperCase()} · ${item.sizeLabel}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: CoopleColors.peach,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: CoopleColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isPaying ? 'Deposit due' : 'Invite',
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$when · ${item.venueName}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            '${item.personName}${item.personAge > 0 ? ', ${item.personAge}' : ''} invited you',
            style: const TextStyle(fontSize: 13, color: CoopleColors.subtext),
          ),
          if (isPending) ...[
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
          ] else if (isPaying) ...[
            const SizedBox(height: 12),
            CooplePrimaryButton(
              label: 'Pay ${AppConfig.depositLabel} and confirm',
              height: 44,
              onPressed: onPay,
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              item.status,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: CoopleColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InboxRequestCard extends StatelessWidget {
  const _InboxRequestCard({
    required this.item,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
  });

  final RequestBoxItem item;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final when = DateFormat('EEE h:mm a').format(item.startsAt);
    return Container(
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
                  '${item.personName}, ${item.personAge}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.vibe} · ${item.sizeLabel} · $when',
                  style: const TextStyle(
                    fontSize: 12,
                    color: CoopleColors.muted,
                  ),
                ),
              ],
            ),
          ),
          CoopleSelectChip(
            label: '✕',
            pill: true,
            selected: false,
            onTap: busy ? () {} : onDecline,
          ),
          const SizedBox(width: 6),
          CoopleSelectChip(
            label: 'Accept',
            pill: true,
            selected: true,
            onTap: busy ? () {} : onAccept,
          ),
        ],
      ),
    );
  }
}

class _SentInviteCard extends StatelessWidget {
  const _SentInviteCard({
    required this.item,
    required this.busy,
    required this.onCancel,
  });

  final RequestBoxItem item;
  final bool busy;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final label = switch (item.status) {
      'not_available' => 'Not available',
      'pending' => 'Waiting',
      'accepted' => 'Accepted',
      'expired' => 'Expired',
      _ => item.status,
    };
    final color = item.status == 'accepted'
        ? CoopleColors.green
        : (item.status == 'pending' ? CoopleColors.peach : CoopleColors.muted);

    return Container(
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
                  item.personName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${item.vibe} · ${item.venueName}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: CoopleColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          if (item.status == 'pending') ...[
            const SizedBox(width: 8),
            CoopleSelectChip(
              label: 'Cancel',
              pill: true,
              selected: false,
              onTap: busy ? () {} : onCancel,
            ),
          ],
        ],
      ),
    );
  }
}

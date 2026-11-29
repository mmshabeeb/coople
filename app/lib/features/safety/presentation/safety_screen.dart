import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../meetup/data/meetup_repository.dart';
import '../data/safety_repository.dart';

class SafetyScreen extends ConsumerStatefulWidget {
  const SafetyScreen({super.key});

  @override
  ConsumerState<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends ConsumerState<SafetyScreen> {
  SafetySummary? _summary;
  bool _loading = true;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        ref.read(safetyRepositoryProvider).loadSummary(),
        ref.read(meetupRepositoryProvider).getOpenToInvites(),
      ]);
      final sum = results[0] as SafetySummary;
      final openInv = results[1] as bool;
      if (!mounted) return;
      setState(() {
        _summary = sum.copyWith(openToInvites: openInv);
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

  Future<void> _saveToggle({
    bool? openToInvites,
    bool? shareLiveTrip,
    bool? safeCheckEnabled,
    bool? hideNearHome,
  }) async {
    final prev = _summary;
    if (prev == null) return;
    setState(() {
      _error = null;
      _summary = prev.copyWith(
        openToInvites: openToInvites,
        shareLiveTrip: shareLiveTrip,
        safeCheckEnabled: safeCheckEnabled,
        hideNearHome: hideNearHome,
      );
    });
    try {
      await ref.read(safetyRepositoryProvider).updateSettings(
            openToInvites: openToInvites,
            shareLiveTrip: shareLiveTrip,
            safeCheckEnabled: safeCheckEnabled,
            hideNearHome: hideNearHome,
          );
      if (openToInvites != null) {
        await ref
            .read(meetupRepositoryProvider)
            .setOpenToInvites(openToInvites);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _summary = prev;
        _error = formatAppError(e);
      });
    }
  }

  Future<void> _editTrustedContact() async {
    final prev = _summary;
    final nameCtrl = TextEditingController(text: prev?.trustedContactName ?? '');
    final phoneCtrl =
        TextEditingController(text: prev?.trustedContactPhone ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CoopleColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Trusted contact',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            const Text(
              'Gets your live trip link on meetup day and immediate SOS alerts.',
              style: TextStyle(fontSize: 13, color: CoopleColors.muted),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('trusted_name_input'),
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Name (e.g. Sister)'),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('trusted_phone_input'),
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone number'),
            ),
            const SizedBox(height: 16),
            CooplePrimaryButton(
              key: const Key('save_trusted_btn'),
              label: 'Save trusted contact',
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final phone = phoneCtrl.text.trim();
                await ref.read(safetyRepositoryProvider).updateSettings(
                      trustedContactName: name.isEmpty ? null : name,
                      trustedContactPhone: phone.isEmpty ? null : phone,
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
                await _load();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openBlockedSheet() async {
    final list = await ref.read(safetyRepositoryProvider).blockedUsers();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: CoopleColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Blocked people (${list.length})',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'You have not blocked anyone.',
                  style: TextStyle(color: CoopleColors.muted),
                ),
              )
            else
              for (final b in list)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(b.maskedName),
                  trailing: TextButton(
                    onPressed: () async {
                      await ref
                          .read(safetyRepositoryProvider)
                          .unblockUser(b.userId);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      await _load();
                    },
                    child: const Text('Unblock'),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _triggerTestSos() async {
    await ref.read(safetyRepositoryProvider).triggerSos(isTest: true);
    if (!mounted) return;
    setState(() {
      _notice =
          'Test SOS ran cleanly. Your trusted contact was NOT alerted.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = _summary;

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
                          'ACCOUNT',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          'Safety centre',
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
              child: _loading || s == null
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
                        if (s.activeTripMeetupId != null) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: CoopleColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: CoopleColors.green),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Live trip active',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: CoopleColors.green,
                                        ),
                                      ),
                                      Text(
                                        'Tap when you are back safely.',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: CoopleColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                FilledButton(
                                  onPressed: () async {
                                    await ref
                                        .read(safetyRepositoryProvider)
                                        .confirmImSafe(s.activeTripMeetupId!);
                                    await _load();
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: CoopleColors.green,
                                    foregroundColor: CoopleColors.bg,
                                  ),
                                  child: const Text("I'm safe"),
                                ),
                              ],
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TRUSTED CONTACT',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CoopleColors.muted,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.trustedContactName ?? 'Not set yet',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          s.trustedContactPhone ??
                                              'Gets your live trip and SOS alerts',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: CoopleColors.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  CoopleSelectChip(
                                    key: const Key('change_trusted_btn'),
                                    label: 'Change',
                                    pill: true,
                                    selected: false,
                                    onTap: _editTrustedContact,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: CoopleColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: CoopleColors.border),
                          ),
                          child: Column(
                            children: [
                              _SwitchRow(
                                switchKey: const Key(
                                  'safety_open_to_invites_switch',
                                ),
                                label: 'Open to meetup invites',
                                subtitle:
                                    'Hosts can find you in Find your Coople: masked name, no photos. Off by default.',
                                value: s.openToInvites,
                                onChanged: (v) =>
                                    _saveToggle(openToInvites: v),
                              ),
                              _SwitchRow(
                                label: 'Share live trip automatically',
                                subtitle:
                                    'From arrival until 1 hour after the meetup',
                                value: s.shareLiveTrip,
                                onChanged: (v) =>
                                    _saveToggle(shareLiveTrip: v),
                              ),
                              _SwitchRow(
                                label: '"I’m safe" check after meetups',
                                subtitle:
                                    'If you don’t answer in 1 hour, your contact is told',
                                value: s.safeCheckEnabled,
                                onChanged: (v) =>
                                    _saveToggle(safeCheckEnabled: v),
                              ),
                              _SwitchRow(
                                label: 'Hide me from meetups near home',
                                subtitle:
                                    'Not shown in meetups within 1 km of your home area',
                                value: s.hideNearHome,
                                onChanged: (v) => _saveToggle(hideNearHome: v),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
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
                              const Text(
                                'MY RECORD',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CoopleColors.muted,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  _StatCol(
                                    value: '${s.strikes}',
                                    label: 'Strikes',
                                  ),
                                  _StatCol(
                                    value: '${s.meetupsAttended}',
                                    label: 'Meetups',
                                  ),
                                  _StatCol(
                                    value: s.hostScore?.toStringAsFixed(1) ??
                                        '—',
                                    label: 'Host score',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Late cancel = 1 strike · no-show = 2 · 3 strikes in 60 days = 30-day pause',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: CoopleColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: CoopleColors.border),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'HOW REPORTS WORK',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CoopleColors.muted,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                '1. Report from any screen, during or after a meetup\n'
                                '2. Urgent reports reach a person within 1 hour\n'
                                '3. 2 separate safety reports = account paused while we check\n'
                                '4. The person is never told who reported them',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: CoopleColors.subtext,
                                  height: 1.65,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            key: const Key('blocked_people_btn'),
                            onPressed: _openBlockedSheet,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: CoopleColors.text,
                              side: const BorderSide(color: CoopleColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text('Blocked people (${s.blockedCount})'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_notice != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: CoopleColors.greenBg,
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
                          const SizedBox(height: 10),
                        ],
                        SizedBox(
                          height: 52,
                          child: OutlinedButton(
                            key: const Key('test_sos_btn'),
                            onPressed: _triggerTestSos,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFF3A1420),
                              foregroundColor: const Color(0xFFFFD6D6),
                              side: const BorderSide(
                                color: CoopleColors.danger,
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Test SOS (no one is alerted)',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    this.switchKey,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final Key? switchKey;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: CoopleColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            key: switchKey,
            value: value,
            activeThumbColor: CoopleColors.text,
            activeTrackColor: CoopleColors.pink,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  const _StatCol({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: CoopleColors.muted),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../data/venue_repository.dart';

class GrpTimerScreen extends ConsumerStatefulWidget {
  const GrpTimerScreen({super.key, required this.meetupId});

  final String meetupId;

  @override
  ConsumerState<GrpTimerScreen> createState() => _GrpTimerScreenState();
}

class _GrpTimerScreenState extends ConsumerState<GrpTimerScreen> {
  List<CheckedInMember> _members = const [];
  TalkTimer? _timer;
  int _secondsLeft = 900;
  Timer? _tick;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(venueRepositoryProvider);
      final results = await Future.wait([
        repo.checkedInMembers(widget.meetupId),
        repo.talkTimer(widget.meetupId),
      ]);
      if (!mounted) return;
      final timer = results[1] as TalkTimer?;
      setState(() {
        _members = results[0] as List<CheckedInMember>;
        _timer = timer;
        _secondsLeft = timer?.secondsLeft ?? 900;
        _loading = false;
      });
      if (timer?.startedAt != null && _tick == null) {
        _tick = Timer.periodic(const Duration(seconds: 1), (t) {
          if (!mounted) {
            t.cancel();
            return;
          }
          if (_secondsLeft > 0) {
            setState(() => _secondsLeft--);
          }
        });
      }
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
    final checked = _members.where((m) => m.checkedIn).length;
    final mm = _secondsLeft ~/ 60;
    final ss = (_secondsLeft % 60).toString().padLeft(2, '0');
    final started = _timer?.startedAt != null;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CoopleBackButton(size: 44, onPressed: () => context.pop()),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GROUP CHECK-IN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                          ),
                        ),
                        Text('Talk timer', style: theme.textTheme.titleLarge),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (_error != null) ...[
                CoopleErrorBanner(message: _error!),
                const SizedBox(height: 12),
              ],
              if (_loading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: CoopleColors.pink),
                  ),
                )
              else
                Expanded(
                  child: ListView(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: CoopleColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: CoopleColors.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Checked in',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  '$checked of ${_members.length}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: CoopleColors.green,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            for (final m in _members)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: m.checkedIn
                                            ? CoopleColors.green
                                            : Colors.transparent,
                                        shape: BoxShape.circle,
                                        border: m.checkedIn
                                            ? null
                                            : Border.all(
                                                color: CoopleColors.border,
                                                width: 2,
                                              ),
                                      ),
                                      alignment: Alignment.center,
                                      child: m.checkedIn
                                          ? const Text(
                                              '✓',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: CoopleColors.bg,
                                              ),
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        '${m.name}${m.isHost ? ' · host' : ''}',
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ),
                                    Text(
                                      m.checkedIn
                                          ? (m.method?.toUpperCase() ?? 'Checked in')
                                          : 'Waiting',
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
                      ),
                      const SizedBox(height: 16),
                      if (started) ...[
                        Center(
                          child: Column(
                            children: [
                              Text(
                                '$mm:$ss',
                                style: theme.textTheme.headlineLarge?.copyWith(
                                  fontSize: 60,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Text(
                                'on all phones · enjoy the meetup',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: CoopleColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        CooplePrimaryButton(
                          label: 'Connect or Pass',
                          onPressed: () =>
                              context.push('/meetup/${widget.meetupId}/pick'),
                        ),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: CoopleColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: CoopleColors.peach),
                          ),
                          child: const Text(
                            'The 15-minute timer starts when everyone checks in (or 30 minutes after start when no-shows drop).',
                            style: TextStyle(fontSize: 13, height: 1.5),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

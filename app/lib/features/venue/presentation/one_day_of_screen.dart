import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../../../services/location_service.dart';
import '../../meetup/data/meetup_repository.dart';
import '../data/venue_repository.dart';

class OneDayOfScreen extends ConsumerStatefulWidget {
  const OneDayOfScreen({super.key, required this.meetupId});

  final String meetupId;

  @override
  ConsumerState<OneDayOfScreen> createState() => _OneDayOfScreenState();
}

class _OneDayOfScreenState extends ConsumerState<OneDayOfScreen> {
  MeetupDetail? _detail;
  List<MeetupUpdate> _updates = const [];
  bool _arrived = false;
  bool _loading = true;
  bool _checkingArrival = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(meetupRepositoryProvider);
      final results = await Future.wait([
        repo.loadMeetupDetail(widget.meetupId),
        repo.loadUpdates(widget.meetupId),
      ]);
      if (!mounted) return;
      setState(() {
        _detail = results[0] as MeetupDetail?;
        _updates = results[1] as List<MeetupUpdate>;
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

  Future<void> _checkArrival() async {
    setState(() {
      _checkingArrival = true;
      _error = null;
    });
    try {
      final pos = await LocationService.current();
      final inside = await ref
          .read(venueRepositoryProvider)
          .recordArrival(widget.meetupId, pos.lat, pos.lng);
      if (!mounted) return;
      setState(() => _arrived = inside);
      if (inside) {
        context.push('/meetup/${widget.meetupId}/taptalk');
      } else {
        setState(() {
          _error = 'Move within 150 m of the spot to open Tap & Talk.';
        });
      }
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _checkingArrival = false);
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

    final diff = d.startsAt.difference(DateTime.now());
    final countdown = diff.inMinutes <= 0
        ? 'Starting now'
        : 'Starts in ${diff.inHours} h ${diff.inMinutes % 60} min';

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
                          'TODAY · ${d.vibe.toUpperCase()} · ${d.sizeLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          countdown,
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
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  if (_arrived) ...[
                    InkWell(
                      onTap: () =>
                          context.push('/meetup/${widget.meetupId}/taptalk'),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: CoopleColors.greenBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: CoopleColors.green),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              radius: 5,
                              backgroundColor: CoopleColors.green,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'You are inside the venue zone',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Open Tap & Talk to find each other',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: CoopleColors.subtext,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text('›', style: TextStyle(fontSize: 18)),
                          ],
                        ),
                      ),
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
                        const Text(
                          'MEETING SPOT',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.muted,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          d.spotName ?? d.venueName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          d.venueName,
                          style: const TextStyle(
                            fontSize: 12,
                            color: CoopleColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () =>
                              context.push('/map/spot/${d.venueId}'),
                          child: const Text(
                            'Open spot',
                            style: TextStyle(
                              fontSize: 13,
                              color: CoopleColors.peach,
                            ),
                          ),
                        ),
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
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'READY CHECK',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.muted,
                            letterSpacing: 0.4,
                          ),
                        ),
                        SizedBox(height: 10),
                        _ReadyRow(label: 'Location while using the app', note: 'On'),
                        _ReadyRow(label: 'Bluetooth', note: 'On'),
                        _ReadyRow(label: 'Microphone for Tap & Talk', note: 'Allowed'),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Updates', style: theme.textTheme.titleMedium),
                            const Text(
                              'Preset only',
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
                          for (final u in _updates)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${u.senderName}: ${u.text}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    CoopleErrorBanner(message: _error!),
                  ],
                  const SizedBox(height: 14),
                  const Text(
                    'Keep Coople open when you get close. Tap & Talk and photos open within 150 m of the spot.',
                    style: TextStyle(
                      fontSize: 12,
                      color: CoopleColors.muted,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
              decoration: const BoxDecoration(
                color: CoopleColors.surfaceLow,
                border: Border(top: BorderSide(color: CoopleColors.border)),
              ),
              child: CooplePrimaryButton(
                key: const Key('dayof_arrived_btn'),
                label: "I'm at the spot · Open Tap & Talk",
                loading: _checkingArrival,
                onPressed: _checkArrival,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadyRow extends StatelessWidget {
  const _ReadyRow({required this.label, required this.note});

  final String label;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: CoopleColors.green,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              '✓',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: CoopleColors.bg,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
          Text(
            note,
            style: const TextStyle(fontSize: 12, color: CoopleColors.muted),
          ),
        ],
      ),
    );
  }
}

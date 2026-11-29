import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../../meetup/data/meetup_repository.dart';
import '../data/venue_repository.dart';

class PickScreen extends ConsumerStatefulWidget {
  const PickScreen({super.key, required this.meetupId});

  final String meetupId;

  @override
  ConsumerState<PickScreen> createState() => _PickScreenState();
}

class _PickScreenState extends ConsumerState<PickScreen> {
  List<CheckedInMember> _candidates = const [];
  final Set<String> _pickedIds = {};
  int _stars = 5;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final detail = await ref
          .read(meetupRepositoryProvider)
          .loadMeetupDetail(widget.meetupId);
      final members = await ref
          .read(venueRepositoryProvider)
          .checkedInMembers(widget.meetupId);
      final myGender = detail?.myGender ?? 'man';
      final opposite = members
          .where((m) => m.checkedIn && m.gender != myGender)
          .toList();

      if (!mounted) return;
      setState(() {
        _candidates = opposite;
        for (final m in opposite) {
          if (m.myDecision == 'connect') _pickedIds.add(m.userId);
        }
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

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(venueRepositoryProvider);
      for (final c in _candidates) {
        await repo.setDecision(
          widget.meetupId,
          c.userId,
          _pickedIds.contains(c.userId),
        );
      }
      await repo.submitRating(widget.meetupId, _stars);
      await repo.recordLeave(widget.meetupId);
      if (mounted) {
        context.go('/meetup/${widget.meetupId}/results');
      }
    } catch (e) {
      setState(() => _error = formatAppError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CONNECT OR PASS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: CoopleColors.peach,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 6),
              Text('Connect or Pass', style: theme.textTheme.headlineLarge),
              const SizedBox(height: 8),
              const Text(
                "Tap everyone you'd like to connect with. Anyone you don't tap is a pass. Nobody sees your choices.",
                style: TextStyle(
                  fontSize: 14,
                  color: CoopleColors.subtext,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Results when you leave the venue · ${_pickedIds.length} connect',
                style: const TextStyle(fontSize: 12, color: CoopleColors.muted),
              ),
              const SizedBox(height: 14),
              if (_error != null) ...[
                CoopleErrorBanner(message: _error!),
                const SizedBox(height: 10),
              ],
              Expanded(
                child: _loading
                    ? const Center(
                        child:
                            CircularProgressIndicator(color: CoopleColors.pink),
                      )
                    : ListView(
                        children: [
                          for (final c in _candidates) ...[
                            InkWell(
                              key: Key('pick_member_${c.userId}'),
                              onTap: () => setState(() {
                                if (_pickedIds.contains(c.userId)) {
                                  _pickedIds.remove(c.userId);
                                } else {
                                  _pickedIds.add(c.userId);
                                }
                              }),
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: _pickedIds.contains(c.userId)
                                      ? CoopleColors.selectedBg
                                      : CoopleColors.surface,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: _pickedIds.contains(c.userId)
                                        ? CoopleColors.pink
                                        : CoopleColors.border,
                                    width: _pickedIds.contains(c.userId) ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 24,
                                      backgroundColor: const Color(0xFF5B4478),
                                      child: Text(
                                        c.name[0].toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: CoopleColors.text,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Text(
                                        '${c.name}, ${c.age}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: _pickedIds.contains(c.userId)
                                            ? CoopleColors.pink
                                            : Colors.transparent,
                                        shape: BoxShape.circle,
                                        border: _pickedIds.contains(c.userId)
                                            ? null
                                            : Border.all(
                                                color: CoopleColors.border,
                                                width: 2,
                                              ),
                                      ),
                                      alignment: Alignment.center,
                                      child: _pickedIds.contains(c.userId)
                                          ? const Text(
                                              '✓',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: CoopleColors.bg,
                                              ),
                                            )
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          const SizedBox(height: 8),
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
                                  'How was the meetup?',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    for (var n = 1; n <= 5; n++) ...[
                                      InkWell(
                                        onTap: () => setState(() => _stars = n),
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: CoopleColors.surfaceLow,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: CoopleColors.border,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.star,
                                            size: 22,
                                            color: n <= _stars
                                                ? CoopleColors.peach
                                                : CoopleColors.mutedDim,
                                          ),
                                        ),
                                      ),
                                      if (n < 5) const SizedBox(width: 8),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 10),
                                InkWell(
                                  onTap: () => context.push('/safety'),
                                  child: const Text(
                                    'Someone made me uncomfortable',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: CoopleColors.peach,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 10),
              CooplePrimaryButton(
                key: const Key('save_choices_btn'),
                label: 'Save my choices',
                loading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

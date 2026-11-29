import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../data/venue_repository.dart';

class GrpResultsScreen extends ConsumerStatefulWidget {
  const GrpResultsScreen({super.key, required this.meetupId});

  final String meetupId;

  @override
  ConsumerState<GrpResultsScreen> createState() => _GrpResultsScreenState();
}

class _GrpResultsScreenState extends ConsumerState<GrpResultsScreen> {
  List<MeetResult> _results = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res =
          await ref.read(venueRepositoryProvider).results(widget.meetupId);
      if (!mounted) return;
      setState(() {
        _results = res;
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
    final matches = _results.where((r) => r.status == 'match').toList();
    final pending = _results.any((r) => r.status == 'pending');

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                          'RESULTS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                          ),
                        ),
                        Text('Your results', style: theme.textTheme.titleLarge),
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
              Expanded(
                child: _loading
                    ? const Center(
                        child:
                            CircularProgressIndicator(color: CoopleColors.pink),
                      )
                    : ListView(
                        children: [
                          const Text(
                            'Only mutual Connects are shown. Nobody sees who passed.',
                            style: TextStyle(
                              fontSize: 13,
                              color: CoopleColors.muted,
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (pending)
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: CoopleColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: CoopleColors.peach),
                              ),
                              child: const Text(
                                'Results release after both leave the venue or 1 hour after the timer ends.',
                                style: TextStyle(fontSize: 14),
                              ),
                            )
                          else if (matches.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: CoopleColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: CoopleColors.border),
                              ),
                              child: const Text(
                                'No match this time. Thanks for showing up!',
                                style: TextStyle(fontSize: 14),
                              ),
                            )
                          else
                            for (final m in matches) ...[
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: CoopleColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: CoopleColors.pink),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "It's a Coople",
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        color: CoopleColors.pink,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'You and ${m.otherFirstName ?? 'your match'} both connected',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    if (m.couponCode != null) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: CoopleColors.surfaceLow,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: CoopleColors.peach,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'SHARED COUPON',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: CoopleColors.peach,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              m.couponOffer ?? '[OFFER]',
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Valid 30 days · both must check in · ${m.couponCode}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: CoopleColors.muted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 12),
                                    CooplePrimaryButton(
                                      label:
                                          'Say hi to ${m.otherFirstName ?? 'them'}',
                                      onPressed: () {
                                        if (m.matchId != null) {
                                          context.go('/chat/${m.matchId}');
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              onPressed: () => context.go('/map'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: CoopleColors.text,
                                side: const BorderSide(
                                  color: CoopleColors.border,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text('Find another meetup'),
                            ),
                          ),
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

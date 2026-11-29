import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../data/meetup_repository.dart';

class OneCreateScreen extends ConsumerStatefulWidget {
  const OneCreateScreen({super.key});

  @override
  ConsumerState<OneCreateScreen> createState() => _OneCreateScreenState();
}

class _OneCreateScreenState extends ConsumerState<OneCreateScreen> {
  int? _vibeId;
  int? _venueId;
  int? _spotId;
  int _dayOffset = 1;
  int _slotIdx = 0;
  final int _minAge = 21;
  int _maxAge = 32;
  bool _approveEach = true;
  bool _submitting = false;
  String? _error;
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  List<DateTime> _timeSlotsFor(Vibe vibe, DateTime day) {
    final startParts = vibe.windowStart.split(':');
    final endParts = vibe.windowEnd.split(':');
    final sh = int.tryParse(startParts.first) ?? 8;
    final sm = int.tryParse(startParts.length > 1 ? startParts[1] : '0') ?? 0;
    final eh = int.tryParse(endParts.first) ?? 20;
    final startDt = DateTime(day.year, day.month, day.day, sh, sm);
    final endDt = DateTime(day.year, day.month, day.day, eh, 0);
    final candidates = <DateTime>[];
    var cursor = startDt.add(const Duration(minutes: 30));
    while (!cursor.isAfter(endDt) && candidates.length < 4) {
      candidates.add(cursor);
      cursor = cursor.add(const Duration(hours: 2));
    }
    if (candidates.isEmpty) candidates.add(startDt);
    return candidates;
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(createCatalogProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: catalogAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: CoopleColors.pink),
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(20),
            child: CoopleErrorBanner(message: err.toString()),
          ),
          data: (catalog) {
            final oneVibes =
                catalog.vibes.where((v) => v.minSize == 1).toList();
            final vibe = oneVibes.firstWhere(
              (v) => v.id == _vibeId,
              orElse: () => oneVibes.first,
            );
            final matchingVenues = catalog.venues
                .where(
                  (ve) =>
                      vibe.venueTypes.isEmpty ||
                      vibe.venueTypes.contains(ve.type),
                )
                .toList();
            final venue = matchingVenues.firstWhere(
              (ve) => ve.id == _venueId,
              orElse: () => matchingVenues.first,
            );
            final spots = catalog.spotsByVenue[venue.id] ?? const [];
            final spot = spots.isEmpty
                ? null
                : spots.firstWhere(
                    (sp) => sp.id == _spotId,
                    orElse: () => spots.first,
                  );

            final baseDay = DateTime.now().add(Duration(days: _dayOffset));
            final slots = _timeSlotsFor(vibe, baseDay);
            final safeSlotIdx = _slotIdx.clamp(0, slots.length - 1);
            final startsAt = slots[safeSlotIdx];

            final isMan = catalog.myGender == 'man';
            final meColor =
                isMan ? CoopleColors.lavender : CoopleColors.peach;
            final otherColor =
                isMan ? CoopleColors.peach : CoopleColors.lavender;
            final meWord = isMan ? "man's" : "woman's";
            final otherWord = isMan ? "woman's" : "man's";

            return Column(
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
                              '1+1 PRIVATE · STEP 1 OF 1',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: CoopleColors.peach,
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              'Plan a 1+1 meetup',
                              style: theme.textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'VIBE',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.muted,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final v in oneVibes)
                              CoopleSelectChip(
                                label: v.name,
                                pill: true,
                                selected: v.id == vibe.id,
                                onTap: () => setState(() {
                                  _vibeId = v.id;
                                  _venueId = null;
                                  _spotId = null;
                                  _slotIdx = 0;
                                  _error = null;
                                }),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Only vibes that work for two people are shown.',
                          style: TextStyle(
                            fontSize: 12,
                            color: CoopleColors.muted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'SPOT',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.muted,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final ve in matchingVenues) ...[
                          InkWell(
                            onTap: () => setState(() {
                              _venueId = ve.id;
                              _spotId = null;
                            }),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: ve.id == venue.id
                                    ? CoopleColors.selectedBg
                                    : CoopleColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: ve.id == venue.id
                                      ? CoopleColors.pink
                                      : CoopleColors.border,
                                  width: ve.id == venue.id ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ve.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if ((catalog.spotsByVenue[ve.id] ?? [])
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      'Meeting spot: ${(catalog.spotsByVenue[ve.id]!).first.name}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: CoopleColors.muted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (spots.length > 1) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final sp in spots)
                                CoopleSelectChip(
                                  label: sp.name,
                                  pill: true,
                                  selected: spot?.id == sp.id,
                                  onTap: () => setState(() => _spotId = sp.id),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        const SizedBox(height: 4),
                        const Text(
                          'WHEN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.muted,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final d in const [1, 2, 3, 4])
                              CoopleSelectChip(
                                label: d == 1
                                    ? 'Tomorrow'
                                    : DateFormat('EEE d MMM').format(
                                        DateTime.now().add(Duration(days: d)),
                                      ),
                                pill: true,
                                selected: _dayOffset == d,
                                onTap: () => setState(() => _dayOffset = d),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (var i = 0; i < slots.length; i++)
                              CoopleSelectChip(
                                label: DateFormat('h:mm a').format(slots[i]),
                                pill: true,
                                selected: safeSlotIdx == i,
                                onTap: () => setState(() => _slotIdx = i),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${vibe.name} runs ${vibe.windowStart} – ${vibe.windowEnd}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: CoopleColors.muted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'WHO CAN JOIN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.muted,
                            letterSpacing: 0.4,
                          ),
                        ),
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
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Age range',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ),
                                  CoopleSelectChip(
                                    label: '−',
                                    pill: true,
                                    selected: false,
                                    onTap: () => setState(() {
                                      if (_maxAge > _minAge + 2) _maxAge--;
                                    }),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: Text(
                                      '$_minAge–$_maxAge',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  CoopleSelectChip(
                                    label: '+',
                                    pill: true,
                                    selected: false,
                                    onTap: () => setState(() {
                                      if (_maxAge < 60) _maxAge++;
                                    }),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: CoopleSelectChip(
                                      label: 'I approve the request',
                                      pill: true,
                                      selected: _approveEach,
                                      onTap: () =>
                                          setState(() => _approveEach = true),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: CoopleSelectChip(
                                      label: 'First verified person',
                                      pill: true,
                                      selected: !_approveEach,
                                      onTap: () =>
                                          setState(() => _approveEach = false),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _approveEach
                                    ? 'You see each request (masked name, age, vibes, host score) and pick one. Others go to the waitlist.'
                                    : 'The first verified person who pays the deposit gets the seat.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: CoopleColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _noteController,
                          maxLength: 140,
                          decoration: const InputDecoration(
                            labelText: 'Optional note (no contact details)',
                            hintText: 'Looking forward to a relaxed chat.',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: CoopleColors.selectedBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: CoopleColors.pink),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SEATS',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CoopleColors.peach,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor: meColor,
                                    child: const Text(
                                      'You',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: CoopleColors.bg,
                                      ),
                                    ),
                                  ),
                                  const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 10),
                                    child: Text(
                                      '+',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: otherColor,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      'You take the $meWord seat.\n1 $otherWord seat opens.',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'No chat before meeting. Preset updates only. Names show as Neh*** until you both connect.',
                          style: TextStyle(
                            fontSize: 12,
                            color: CoopleColors.muted,
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          CoopleErrorBanner(message: _error!),
                        ],
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
                  decoration: const BoxDecoration(
                    color: CoopleColors.surfaceLow,
                    border: Border(top: BorderSide(color: CoopleColors.border)),
                  ),
                  child: CooplePrimaryButton(
                    label: 'Publish ${vibe.name} 1+1',
                    loading: _submitting,
                    onPressed: () async {
                      setState(() {
                        _submitting = true;
                        _error = null;
                      });
                      try {
                        final id = await ref
                            .read(meetupRepositoryProvider)
                            .createMeetup(
                              vibeId: vibe.id,
                              venueId: venue.id,
                              spotId: spot?.id,
                              startsAt: startsAt,
                              size: 1,
                              note: _noteController.text.trim().isEmpty
                                  ? null
                                  : _noteController.text.trim(),
                              approveEach: _approveEach,
                              minAge: _minAge,
                              maxAge: _maxAge,
                            );
                        if (context.mounted) {
                          context.go('/meetup/$id/host');
                        }
                      } catch (e) {
                        setState(() => _error = formatAppError(e));
                      } finally {
                        if (mounted) setState(() => _submitting = false);
                      }
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

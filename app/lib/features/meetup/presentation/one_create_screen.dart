import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/utils/verify_gate.dart';
import '../../../core/widgets/coople_icons.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../../data/models.dart';
import '../data/meetup_repository.dart';
import 'create_pickers.dart';

class OneCreateScreen extends ConsumerStatefulWidget {
  const OneCreateScreen({super.key, this.initialVenueId});

  final int? initialVenueId;

  @override
  ConsumerState<OneCreateScreen> createState() => _OneCreateScreenState();
}

class _OneCreateScreenState extends ConsumerState<OneCreateScreen> {
  int? _vibeId;
  int? _interestId;
  int? _venueId;

  @override
  void initState() {
    super.initState();
    _venueId = widget.initialVenueId;
  }
  int? _spotId;
  int _dayOffset = 1;
  DateTime? _customDate;
  int _slotIdx = 0;
  TimeOfDay? _customTime;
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

            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            final baseDay = _customDate ?? today.add(Duration(days: _dayOffset));
            final slots = _timeSlotsFor(vibe, baseDay);
            final safeSlotIdx = _slotIdx.clamp(0, slots.length - 1);
            final startsAt = _customTime != null
                ? DateTime(
                    baseDay.year,
                    baseDay.month,
                    baseDay.day,
                    _customTime!.hour,
                    _customTime!.minute,
                  )
                : slots[safeSlotIdx];

            Interest? selectedInterest;
            if (_interestId != null) {
              for (final item in catalog.interests) {
                if (item.id == _interestId) selectedInterest = item;
              }
            }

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
                          'VIBE & INTEREST',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.muted,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          key: const Key('one_pick_vibe_btn'),
                          onTap: () async {
                            final picked = await Navigator.of(context)
                                .push<VibeInterestSelection>(
                              MaterialPageRoute(
                                builder: (_) => VibeInterestPickerPage(
                                  vibes: oneVibes,
                                  interests: catalog.interests,
                                  initialVibeId: vibe.id,
                                  initialInterestId: selectedInterest?.id,
                                ),
                              ),
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _vibeId = picked.vibeId;
                                _interestId = picked.interestId;
                                _venueId = null;
                                _spotId = null;
                                _slotIdx = 0;
                                _customTime = null;
                                _error = null;
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: CoopleColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: CoopleColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: CoopleSvgPaths.vibeColor(vibe.icon),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: CoopleIcon(
                                    svgPath: CoopleSvgPaths.vibePath(vibe.icon),
                                    size: 20,
                                    color: CoopleColors.bg,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        vibe.name,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        selectedInterest != null
                                            ? 'Interest: ${selectedInterest.name}'
                                            : 'Tap to pick vibe & interest',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: CoopleColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: CoopleColors.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'SPOT BY LOCATION',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.muted,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          key: const Key('one_pick_spot_btn'),
                          onTap: () async {
                            final picked = await Navigator.of(context)
                                .push<SpotLocationSelection>(
                              MaterialPageRoute(
                                builder: (_) => SpotLocationPickerPage(
                                  venues: matchingVenues,
                                  spotsByVenue: catalog.spotsByVenue,
                                  initialVenueId: venue.id,
                                  initialSpotId: spot?.id,
                                ),
                              ),
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _venueId = picked.venueId;
                                _spotId = picked.spotId;
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: CoopleColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: CoopleColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: CoopleColors.selectedBg,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.place_outlined,
                                    size: 20,
                                    color: CoopleColors.peach,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        venue.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${venue.area}${spot != null ? ' · ${spot.name}' : ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: CoopleColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: CoopleColors.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'DAY & TIME',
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
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            CoopleSelectChip(
                              label: 'Today',
                              pill: true,
                              selected: _customDate == null && _dayOffset == 0,
                              onTap: () => setState(() {
                                _customDate = null;
                                _dayOffset = 0;
                              }),
                            ),
                            CoopleSelectChip(
                              label: 'Tomorrow',
                              pill: true,
                              selected: _customDate == null && _dayOffset == 1,
                              onTap: () => setState(() {
                                _customDate = null;
                                _dayOffset = 1;
                              }),
                            ),
                            if (_customDate != null)
                              CoopleSelectChip(
                                label: DateFormat('EEE d MMM')
                                    .format(_customDate!),
                                pill: true,
                                selected: true,
                                onTap: () {},
                              ),
                            InkWell(
                              key: const Key('one_date_picker_btn'),
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: baseDay,
                                  firstDate: today,
                                  lastDate: today.add(const Duration(days: 30)),
                                );
                                if (picked != null && mounted) {
                                  setState(() => _customDate = picked);
                                }
                              },
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                height: 38,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: _customDate != null
                                      ? CoopleColors.selectedBg
                                      : CoopleColors.surface,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: _customDate != null
                                        ? CoopleColors.pink
                                        : CoopleColors.border,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.calendar_month_outlined,
                                      size: 16,
                                      color: CoopleColors.text,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Pick date',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (var i = 0; i < slots.length; i++)
                              CoopleSelectChip(
                                label: DateFormat('h:mm a').format(slots[i]),
                                pill: true,
                                selected:
                                    _customTime == null && safeSlotIdx == i,
                                onTap: () => setState(() {
                                  _customTime = null;
                                  _slotIdx = i;
                                }),
                              ),
                            InkWell(
                              key: const Key('one_time_picker_btn'),
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.fromDateTime(startsAt),
                                );
                                if (picked != null && mounted) {
                                  setState(() => _customTime = picked);
                                }
                              },
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                height: 38,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: _customTime != null
                                      ? CoopleColors.selectedBg
                                      : CoopleColors.surface,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: _customTime != null
                                        ? CoopleColors.pink
                                        : CoopleColors.border,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.access_time_outlined,
                                      size: 16,
                                      color: CoopleColors.text,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _customTime != null
                                          ? DateFormat('h:mm a')
                                              .format(startsAt)
                                          : 'Pick time',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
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
                      final allowed = await requireSelfieVerification(
                        context,
                        ref,
                        action: 'host a meetup',
                      );
                      if (!allowed) return;
                      setState(() {
                        _submitting = true;
                        _error = null;
                      });
                      try {
                        final rawNote = _noteController.text.trim();
                        final combinedNote = selectedInterest == null
                            ? (rawNote.isEmpty ? null : rawNote)
                            : rawNote.isEmpty
                                ? 'Interest: ${selectedInterest.name}'
                                : '${selectedInterest.name} · $rawNote';
                        final id = await ref
                            .read(meetupRepositoryProvider)
                            .createMeetup(
                              vibeId: vibe.id,
                              venueId: venue.id,
                              spotId: spot?.id,
                              startsAt: startsAt,
                              size: 1,
                              note: combinedNote,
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

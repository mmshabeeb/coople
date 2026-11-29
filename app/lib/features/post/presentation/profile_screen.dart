import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_bottom_nav.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../../auth/data/auth_repository.dart';
import '../data/post_repository.dart';

enum _ProfileViewMode { edit, beforeMeeting, afterMatch }

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  _ProfileViewMode _mode = _ProfileViewMode.edit;
  FullProfileData? _data;
  bool _loading = true;
  bool _needsOnboarding = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _needsOnboarding = false;
      _error = null;
    });
    try {
      final d = await ref.read(postRepositoryProvider).loadMyFullProfile();
      if (!mounted) return;
      setState(() {
        _data = d;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final isMissingProfile =
          e is StateError && e.message == 'Profile not created yet';
      setState(() {
        _needsOnboarding = isMissingProfile;
        _error = isMissingProfile ? null : formatAppError(e);
        _loading = false;
      });
    }
  }

  Future<void> _editDetailsSheet(FullProfileData d) async {
    final jobCtrl = TextEditingController(text: d.jobTitle ?? '');
    final dietCtrl = TextEditingController(text: d.diet ?? '');
    final drinksCtrl = TextEditingController(text: d.drinks ?? '');
    final smokesCtrl = TextEditingController(text: d.smokes ?? '');
    var saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CoopleColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit optional details',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: jobCtrl,
                  decoration: const InputDecoration(labelText: 'Work / role'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: dietCtrl,
                  decoration: const InputDecoration(labelText: 'Diet'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: drinksCtrl,
                        decoration: const InputDecoration(labelText: 'Drinks'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: smokesCtrl,
                        decoration: const InputDecoration(labelText: 'Smokes'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CooplePrimaryButton(
                  label: 'Save details',
                  loading: saving,
                  onPressed: () async {
                    setModalState(() => saving = true);
                    await ref.read(postRepositoryProvider).updateProfileDetails(
                          jobTitle: jobCtrl.text.trim().isEmpty
                              ? null
                              : jobCtrl.text.trim(),
                          diet: dietCtrl.text.trim().isEmpty
                              ? null
                              : dietCtrl.text.trim(),
                          drinks: drinksCtrl.text.trim().isEmpty
                              ? null
                              : drinksCtrl.text.trim(),
                          smokes: smokesCtrl.text.trim().isEmpty
                              ? null
                              : smokesCtrl.text.trim(),
                        );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    await _load();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final d = _data;
    final showPhotos = _mode != _ProfileViewMode.beforeMeeting;
    final showFull = _mode != _ProfileViewMode.beforeMeeting;
    final isSelf = _mode == _ProfileViewMode.edit;

    final viewNote = switch (_mode) {
      _ProfileViewMode.edit => 'Your full profile. Tap any part to change it.',
      _ProfileViewMode.beforeMeeting =>
        'What people see before meeting: masked name, no photos, no number.',
      _ProfileViewMode.afterMatch => 'What a mutual match sees.',
    };

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('My profile', style: theme.textTheme.headlineMedium),
                  InkWell(
                    key: const Key('profile_safety_btn'),
                    onTap: () => context.push('/safety'),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: CoopleColors.surface,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.settings_outlined,
                        color: CoopleColors.text,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: CoopleColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        for (final entry in const [
                          (mode: _ProfileViewMode.edit, label: 'Edit'),
                          (
                            mode: _ProfileViewMode.beforeMeeting,
                            label: 'Before meeting',
                          ),
                          (
                            mode: _ProfileViewMode.afterMatch,
                            label: 'After match',
                          ),
                        ])
                          Expanded(
                            child: InkWell(
                              key: Key('profile_view_${entry.mode.name}'),
                              onTap: () => setState(() => _mode = entry.mode),
                              borderRadius: BorderRadius.circular(9),
                              child: Container(
                                height: 36,
                                decoration: BoxDecoration(
                                  color: _mode == entry.mode
                                      ? CoopleColors.pink
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  entry.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: _mode == entry.mode
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    color: _mode == entry.mode
                                        ? CoopleColors.bg
                                        : CoopleColors.subtext,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    viewNote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: CoopleColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: CoopleColors.pink),
                    )
                  : _needsOnboarding
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Finish setting up your profile',
                                  style: theme.textTheme.titleLarge,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Complete your quick onboarding so others can meet you at Calicut spots.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: CoopleColors.muted,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
                                CooplePrimaryButton(
                                  label: 'Complete profile',
                                  onPressed: () =>
                                      context.go('/onboarding/basics'),
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: OutlinedButton(
                                    onPressed: () async {
                                      await ref
                                          .read(authRepositoryProvider)
                                          .signOut();
                                      if (!context.mounted) return;
                                      context.go('/login');
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: CoopleColors.text,
                                      side: const BorderSide(
                                        color: CoopleColors.border,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: const Text('Sign out'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                  : _error != null || d == null
                      ? Padding(
                          padding: const EdgeInsets.all(20),
                          child: CoopleErrorBanner(
                            message: _error ?? 'Could not load profile',
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          children: [
                            if (showPhotos) ...[
                              SizedBox(
                                height: 196,
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF7A4A5E),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          d.firstName[0].toUpperCase(),
                                          style: theme.textTheme.headlineLarge
                                              ?.copyWith(fontSize: 44),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF5E3A55),
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Expanded(
                                            child: InkWell(
                                              onTap: () =>
                                                  context.push('/verify'),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  border: Border.all(
                                                    color:
                                                        CoopleColors.mutedDim,
                                                    width: 2,
                                                  ),
                                                ),
                                                alignment: Alignment.center,
                                                child: const Text(
                                                  '+ Photo',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: CoopleColors.muted,
                                                  ),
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
                              const SizedBox(height: 14),
                            ],
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _mode == _ProfileViewMode.beforeMeeting
                                        ? '${d.maskedName}, ${d.age}'
                                        : '${d.firstName}, ${d.age}',
                                    style: theme.textTheme.titleLarge
                                        ?.copyWith(fontSize: 22),
                                  ),
                                ),
                                if (d.verified) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: CoopleColors.greenBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Text(
                                      '✓ Verified',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: CoopleColors.green,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Here for ${d.intent.replaceAll('_', ' ')}'
                              '${d.languages.isNotEmpty ? ' · ${d.languages.join(', ')}' : ''}'
                              '${d.hostScore != null ? ' · ${d.hostScore!.toStringAsFixed(1)} host score' : ''}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: CoopleColors.muted,
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (isSelf) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: CoopleColors.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border:
                                      Border.all(color: CoopleColors.border),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Profile ${d.completenessPercent}% complete',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        InkWell(
                                          onTap: () => _editDetailsSheet(d),
                                          child: const Text(
                                            'Edit details',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: CoopleColors.peach,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: d.completenessPercent / 100,
                                        minHeight: 6,
                                        backgroundColor: CoopleColors.border,
                                        valueColor:
                                            const AlwaysStoppedAnimation(
                                          CoopleColors.pink,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            const Text(
                              'VIBES',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: CoopleColors.muted,
                                letterSpacing: 0.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final v in d.vibes)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: CoopleColors.border,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      v,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                              ],
                            ),
                            if (showFull) ...[
                              const SizedBox(height: 14),
                              for (final p in d.prompts) ...[
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: CoopleColors.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border:
                                        Border.all(color: CoopleColors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.question,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: CoopleColors.peach,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        p.answer,
                                        style:
                                            theme.textTheme.titleMedium?.copyWith(
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (d.interests.isNotEmpty) ...[
                                const Text(
                                  'INTERESTS',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: CoopleColors.muted,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final i in d.interests)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: CoopleColors.border,
                                          ),
                                        ),
                                        child: Text(
                                          i,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                              ],
                              Row(
                                children: [
                                  Expanded(
                                    child: _InfoTile(
                                      label: 'Work',
                                      value: d.jobTitle ?? 'Not set',
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _InfoTile(
                                      label: 'Diet',
                                      value: d.diet ?? 'Not set',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: _InfoTile(
                                      label: 'Height',
                                      value: d.heightCm != null
                                          ? '${d.heightCm} cm'
                                          : 'Not set',
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _InfoTile(
                                      label: 'Drinks / smokes',
                                      value:
                                          '${d.drinks ?? '—'} / ${d.smokes ?? '—'}',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'FAVOURITE SPOTS',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: CoopleColors.muted,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => context.push('/map/alerts'),
                                    child: const Text(
                                      'Spot alerts ›',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: CoopleColors.peach,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                d.spots.isNotEmpty
                                    ? d.spots.join(' · ')
                                    : 'No favourite spots saved yet',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                            if (isSelf) ...[
                              const SizedBox(height: 20),
                              SizedBox(
                                height: 48,
                                child: OutlinedButton(
                                  onPressed: () async {
                                    await ref
                                        .read(authRepositoryProvider)
                                        .signOut();
                                    if (context.mounted) context.go('/login');
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: CoopleColors.subtext,
                                    side: const BorderSide(
                                      color: CoopleColors.border,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text('Sign out'),
                                ),
                              ),
                            ],
                          ],
                        ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CoopleBottomNav(activeIndex: 4),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: CoopleColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: CoopleColors.muted),
          ),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}

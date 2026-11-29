import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import 'onboarding_controller.dart';

class OnbVibesScreen extends ConsumerStatefulWidget {
  const OnbVibesScreen({super.key});

  @override
  ConsumerState<OnbVibesScreen> createState() => _OnbVibesScreenState();
}

class _OnbVibesScreenState extends ConsumerState<OnbVibesScreen> {
  String _activeCategory = 'food';

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(onboardingCatalogProvider);
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final theme = Theme.of(context);

    final pickedCount = state.selectedVibeIds.length;
    final countLabel =
        pickedCount >= 5 ? '$pickedCount picked' : '$pickedCount of 5 picked';
    final countColor =
        pickedCount >= 5 ? CoopleColors.green : CoopleColors.peach;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: catalogAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: CoopleColors.pink),
                ),
                error: (err, _) => Padding(
                  padding: const EdgeInsets.all(20),
                  child: CoopleErrorBanner(message: err.toString()),
                ),
                data: (catalog) {
                  final categories = <String>[];
                  for (final item in catalog.interests) {
                    if (!categories.contains(item.category)) {
                      categories.add(item.category);
                    }
                  }
                  if (categories.isNotEmpty &&
                      !categories.contains(_activeCategory)) {
                    _activeCategory = categories.first;
                  }
                  final activeInterests = catalog.interests
                      .where((i) => i.category == _activeCategory)
                      .toList();

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CoopleProgressBars(activeStep: 5),
                        const SizedBox(height: 14),
                        const Text(
                          'Step 5 of 8',
                          style: TextStyle(
                            fontSize: 12,
                            color: CoopleColors.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your vibes',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontSize: 26,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Pick at least 5. We'll show you meetups that fit.",
                          style: TextStyle(
                            fontSize: 13,
                            color: CoopleColors.muted,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final vibe in catalog.vibes)
                              CoopleSelectChip(
                                key: Key('vibe_${vibe.id}'),
                                label: vibe.name,
                                pill: true,
                                selected:
                                    state.selectedVibeIds.contains(vibe.id),
                                onTap: () => controller.toggleVibe(vibe.id),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          countLabel,
                          key: const Key('vibes_count_label'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: countColor,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(),
                        ),
                        RichText(
                          text: TextSpan(
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 18,
                            ),
                            children: const [
                              TextSpan(text: 'Interests '),
                              TextSpan(
                                text: 'optional · up to 5 each',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: CoopleColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final cat in categories) ...[
                                _CategoryTab(
                                  label: _cap(cat),
                                  selected: _activeCategory == cat,
                                  onTap: () =>
                                      setState(() => _activeCategory = cat),
                                ),
                                const SizedBox(width: 6),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final interest in activeInterests)
                              CoopleSelectChip(
                                label: interest.name,
                                pill: true,
                                selected: state.selectedInterestIds
                                    .contains(interest.id),
                                onTap: () => controller.toggleInterest(
                                  interest,
                                  catalog.interests,
                                ),
                              ),
                          ],
                        ),
                        if (state.error != null) ...[
                          const SizedBox(height: 14),
                          CoopleErrorBanner(message: state.error!),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
              child: Row(
                children: [
                  CoopleBackButton(
                    onPressed: () => context.go('/onboarding/basics'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CooplePrimaryButton(
                      label: 'Continue',
                      onPressed: () {
                        if (controller.validateVibes()) {
                          context.go('/onboarding/spots');
                        }
                      },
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

  static String _cap(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? CoopleColors.border : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? CoopleColors.text : CoopleColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

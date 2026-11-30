import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/coople_theme.dart';
import '../../../core/utils/verify_gate.dart';
import '../../../core/widgets/coople_widgets.dart';

class CreatePickScreen extends ConsumerWidget {
  const CreatePickScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        context.canPop() ? context.pop() : context.go('/home');
      },
      child: Scaffold(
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
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CREATE',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          'What are you planning?',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              InkWell(
                key: const Key('pick_one_on_one'),
                onTap: () async {
                  final allowed = await requireSelfieVerification(
                    context,
                    ref,
                    action: 'host a meetup',
                  );
                  if (allowed && context.mounted) context.push('/create/one');
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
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
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: CoopleColors.lavender,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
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
                            padding: EdgeInsets.symmetric(horizontal: 10),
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
                                color: CoopleColors.peach,
                                width: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '1+1 private',
                        style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'One seat opens for the other gender. You pick who joins. 5-minute talk timer.',
                        style: TextStyle(
                          fontSize: 13,
                          color: CoopleColors.muted,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Coffee · walk · brunch · sunset · night drive',
                        style: TextStyle(
                          fontSize: 12,
                          color: CoopleColors.peach,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              InkWell(
                key: const Key('pick_group'),
                onTap: () async {
                  final allowed = await requireSelfieVerification(
                    context,
                    ref,
                    action: 'host a meetup',
                  );
                  if (allowed && context.mounted) context.push('/create/group');
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: CoopleColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: CoopleColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: CoopleColors.lavender,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'You',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: CoopleColors.bg,
                              ),
                            ),
                          ),
                          for (var i = 0; i < 2; i++)
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: CoopleColors.lavender,
                                  width: 2,
                                ),
                              ),
                            ),
                          for (var i = 0; i < 3; i++)
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: CoopleColors.peach,
                                  width: 2,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Group',
                        style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '2+2 up to 5+5 at launch. Equal men and women, always. Fill it by 3 hours before, or shrink. 15-minute talk timer.',
                        style: TextStyle(
                          fontSize: 13,
                          color: CoopleColors.muted,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Walks · football · board games · brunch · parties',
                        style: TextStyle(
                          fontSize: 12,
                          color: CoopleColors.peach,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              const Text(
                'You can host up to 2 upcoming meetups. Only approved public spots.',
                style: TextStyle(
                  fontSize: 12,
                  color: CoopleColors.muted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

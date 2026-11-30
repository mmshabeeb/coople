import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/coople_theme.dart';
import '../widgets/coople_widgets.dart';
import '../../features/trust/data/trust_repository.dart';

/// Shows a bottom sheet explaining why selfie verification is needed
/// and offering a CTA to start it.
///
/// Returns `true` if the user is already verified (caller may proceed),
/// `false` if the gate was shown and the user is NOT yet verified.
Future<bool> requireSelfieVerification(
  BuildContext context,
  WidgetRef ref, {
  required String action, // e.g. 'join a meetup' or 'host a meetup'
}) async {
  final isVerified =
      await ref.read(trustRepositoryProvider).isVerified();
  if (isVerified) return true;

  if (!context.mounted) return false;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: CoopleColors.surfaceLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _VerifyGateSheet(action: action),
  );
  return false;
}

class _VerifyGateSheet extends StatelessWidget {
  const _VerifyGateSheet({required this.action});

  final String action;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: CoopleColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: CoopleColors.selectedBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: CoopleColors.pink),
              ),
              alignment: Alignment.center,
              child: const Text('🤳', style: TextStyle(fontSize: 28)),
            ),
            const SizedBox(height: 16),
            Text(
              'Selfie verification required',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'To $action on Coople, you need to complete a quick selfie '
              'verification. This keeps every meetup safe and genuine.',
              style: const TextStyle(
                fontSize: 14,
                color: CoopleColors.muted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'It takes under 30 seconds — just a few head movements.',
              style: TextStyle(fontSize: 13, color: CoopleColors.subtext),
            ),
            const SizedBox(height: 24),
            CooplePrimaryButton(
              label: 'Start selfie verification',
              onPressed: () {
                Navigator.of(context).pop();
                context.push('/verify/selfie');
              },
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Not now',
                  style: TextStyle(color: CoopleColors.muted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

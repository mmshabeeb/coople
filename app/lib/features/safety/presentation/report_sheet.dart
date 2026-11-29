import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../data/safety_repository.dart';

Future<void> showReportUserSheet(
  BuildContext context,
  WidgetRef ref, {
  required String reportedUserId,
  required String displayName,
  String? meetupId,
}) async {
  const reasons = [
    'Made me uncomfortable',
    'No-show or walked out',
    'Shared contact info early',
    'Fake profile or different person',
    'Harassment or unsafe behaviour',
  ];
  var selected = reasons.first;
  var urgent = false;
  final detailsCtrl = TextEditingController();
  var submitting = false;
  String? error;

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
                'Report $displayName',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              const Text(
                'They are never told who reported them, and you are kept apart immediately.',
                style: TextStyle(fontSize: 13, color: CoopleColors.muted),
              ),
              const SizedBox(height: 12),
              if (error != null) ...[
                CoopleErrorBanner(message: error!),
                const SizedBox(height: 10),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final r in reasons)
                    CoopleSelectChip(
                      label: r,
                      pill: true,
                      selected: selected == r,
                      onTap: () => setModalState(() => selected = r),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: CoopleColors.pink,
                title: const Text(
                  'Urgent (reach a person within 1 hour)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: urgent,
                onChanged: (v) => setModalState(() => urgent = v),
              ),
              TextField(
                controller: detailsCtrl,
                maxLines: 2,
                maxLength: 500,
                decoration: const InputDecoration(
                  hintText: 'Optional details for the safety team',
                ),
              ),
              const SizedBox(height: 10),
              CooplePrimaryButton(
                label: 'Submit report',
                loading: submitting,
                onPressed: () async {
                  setModalState(() {
                    submitting = true;
                    error = null;
                  });
                  try {
                    await ref.read(safetyRepositoryProvider).fileReport(
                          reportedUserId: reportedUserId,
                          reason: selected,
                          details: detailsCtrl.text.trim().isEmpty
                              ? null
                              : detailsCtrl.text.trim(),
                          meetupId: meetupId,
                          urgent: urgent,
                        );
                    if (ctx.mounted) {
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Report sent. This person has been blocked for you.',
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    setModalState(() {
                      submitting = false;
                      error = formatAppError(e);
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

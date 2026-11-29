import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_icons.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../domain/onboarding_models.dart';
import 'onboarding_controller.dart';

class OnbSpotsScreen extends ConsumerWidget {
  const OnbSpotsScreen({super.key});

  static const _pinOffsets = <Offset>[
    Offset(0.20, 0.40),
    Offset(0.57, 0.47),
    Offset(0.27, 0.76),
    Offset(0.84, 0.28),
    Offset(0.65, 0.72),
    Offset(0.42, 0.24),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(onboardingCatalogProvider);
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final theme = Theme.of(context);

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
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CoopleProgressBars(activeStep: 7),
                        const SizedBox(height: 14),
                        const Text(
                          'Steps 6–7 of 8',
                          style: TextStyle(
                            fontSize: 12,
                            color: CoopleColors.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Favourite spots',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontSize: 26,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Pick at least 2. We'll tell you when a meetup opens there.",
                          style: TextStyle(
                            fontSize: 13,
                            color: CoopleColors.muted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _MiniSpotsMap(
                          venues: catalog.venues,
                          selectedVenueIds: state.spotAlerts.keys.toSet(),
                          pinOffsets: _pinOffsets,
                        ),
                        const SizedBox(height: 12),
                        for (var i = 0; i < catalog.venues.length; i++) ...[
                          _SpotTile(
                            number: i + 1,
                            venue: catalog.venues[i],
                            added: state.spotAlerts
                                .containsKey(catalog.venues[i].id),
                            notifyOn:
                                state.spotAlerts[catalog.venues[i].id] ?? false,
                            onToggleAdd: () =>
                                controller.toggleSpot(catalog.venues[i].id),
                            onToggleAlert: () => controller
                                .toggleSpotAlert(catalog.venues[i].id),
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 6),
                        const Text(
                          'When are you free?',
                          style: TextStyle(
                            fontSize: 12,
                            color: CoopleColors.muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final slot in FreeTimeSlot.values)
                              CoopleSelectChip(
                                label: slot.label,
                                pill: true,
                                selected: state.freeTimes.contains(slot),
                                onTap: () => controller.toggleFreeTime(slot),
                              ),
                          ],
                        ),
                        if (state.error != null) ...[
                          const SizedBox(height: 12),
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
                    onPressed: () => context.go('/onboarding/vibes'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CooplePrimaryButton(
                      label: 'Continue to verification',
                      loading: state.saving,
                      onPressed: () async {
                        final ok = await controller.submit();
                        if (ok && context.mounted) {
                          context.go('/verify');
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
}

class _MiniSpotsMap extends StatelessWidget {
  const _MiniSpotsMap({
    required this.venues,
    required this.selectedVenueIds,
    required this.pinOffsets,
  });

  final List<VenueOption> venues;
  final Set<int> selectedVenueIds;
  final List<Offset> pinOffsets;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 150,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                CustomPaint(
                  size: Size(constraints.maxWidth, 150),
                  painter: _CalicutSketchPainter(),
                ),
                for (var i = 0;
                    i < venues.length && i < pinOffsets.length;
                    i++)
                  Positioned(
                    left: constraints.maxWidth * pinOffsets[i].dx - 14,
                    top: 150 * pinOffsets[i].dy - 14,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: selectedVenueIds.contains(venues[i].id)
                            ? CoopleColors.pink
                            : CoopleColors.muted,
                        shape: BoxShape.circle,
                        border: Border.all(color: CoopleColors.bg, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: CoopleColors.bg,
                        ),
                      ),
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

class _CalicutSketchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFF221236);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final seaPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.14, 0)
      ..quadraticBezierTo(
        size.width * 0.11,
        size.height * 0.35,
        size.width * 0.16,
        size.height * 0.65,
      )
      ..lineTo(size.width * 0.11, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(seaPath, Paint()..color = const Color(0xFF1A2E4A));

    final roadPaint = Paint()
      ..color = CoopleColors.border
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(size.width * 0.20, size.height * 0.20),
      Offset(size.width, size.height * 0.20),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.17, size.height * 0.63),
      Offset(size.width, size.height * 0.63),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.43, 0),
      Offset(size.width * 0.43, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.74, 0),
      Offset(size.width * 0.74, size.height),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SpotTile extends StatelessWidget {
  const _SpotTile({
    required this.number,
    required this.venue,
    required this.added,
    required this.notifyOn,
    required this.onToggleAdd,
    required this.onToggleAlert,
  });

  final int number;
  final VenueOption venue;
  final bool added;
  final bool notifyOn;
  final VoidCallback onToggleAdd;
  final VoidCallback onToggleAlert;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: CoopleColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CoopleColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(
              color: CoopleColors.border,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: CoopleColors.text,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  venue.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: CoopleColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  venue.meta,
                  style: const TextStyle(
                    fontSize: 11,
                    color: CoopleColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Alerts for ${venue.name}',
            child: InkWell(
              onTap: added ? onToggleAlert : null,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: added && notifyOn
                      ? CoopleColors.border
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: CoopleColors.border),
                ),
                alignment: Alignment.center,
                child: CoopleIcon(
                  svgPath: CoopleSvgPaths.bell,
                  size: 16,
                  color: added && notifyOn
                      ? CoopleColors.peach
                      : CoopleColors.mutedDim,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            key: Key('spot_add_${venue.id}'),
            onTap: onToggleAdd,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              constraints: const BoxConstraints(minWidth: 68, minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: added ? CoopleColors.pink : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: added
                    ? null
                    : Border.all(color: CoopleColors.border),
              ),
              alignment: Alignment.center,
              child: Text(
                added ? 'Added' : 'Add',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: added ? CoopleColors.bg : CoopleColors.text,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

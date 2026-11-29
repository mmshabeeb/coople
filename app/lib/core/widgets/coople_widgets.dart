import 'package:flutter/material.dart';

import '../theme/coople_theme.dart';
import 'coople_icons.dart';

class CoopleProgressBars extends StatelessWidget {
  const CoopleProgressBars({
    super.key,
    required this.activeStep,
    this.totalSteps = 8,
  });

  final int activeStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        final active = index < activeStep;
        return Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(right: index == totalSteps - 1 ? 0 : 4),
            decoration: BoxDecoration(
              color: active ? CoopleColors.pink : CoopleColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }
}

class CooplePrimaryButton extends StatelessWidget {
  const CooplePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: CoopleColors.pink,
          disabledBackgroundColor: CoopleColors.border,
          foregroundColor: CoopleColors.bg,
          disabledForegroundColor: CoopleColors.muted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: CoopleColors.bg,
                ),
              )
            : Text(label),
      ),
    );
  }
}

class CoopleBackButton extends StatelessWidget {
  const CoopleBackButton({
    super.key,
    required this.onPressed,
    this.size = 52,
  });

  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: CoopleColors.border),
            color: CoopleColors.surfaceLow,
          ),
          alignment: Alignment.center,
          child: const CoopleIcon(
            svgPath: CoopleSvgPaths.back,
            size: 20,
            strokeWidth: 2.2,
          ),
        ),
      ),
    );
  }
}

class CoopleSelectChip extends StatelessWidget {
  const CoopleSelectChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.pill = false,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool pill;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final bg = pill
        ? (selected ? CoopleColors.pink : CoopleColors.surface)
        : (selected ? CoopleColors.selectedBg : CoopleColors.surface);
    final borderColor = selected ? CoopleColors.pink : CoopleColors.border;
    final borderWidth = pill ? 1.0 : (selected ? 2.0 : 1.0);
    final textColor =
        pill && selected ? CoopleColors.bg : CoopleColors.text;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(pill ? 999 : 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(pill ? 999 : 12),
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: pill ? 13 : 14,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      color: textColor,
                    ),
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

class CoopleErrorBanner extends StatelessWidget {
  const CoopleErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CoopleColors.dangerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CoopleColors.danger),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: CoopleColors.dangerText,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

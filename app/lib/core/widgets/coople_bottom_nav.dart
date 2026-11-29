import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/coople_theme.dart';
import 'coople_icons.dart';

class CoopleBottomNav extends StatelessWidget {
  const CoopleBottomNav({super.key, required this.activeIndex});

  /// 0 = Home, 1 = Map, 3 = Meetups, 4 = Profile
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      decoration: const BoxDecoration(
        color: CoopleColors.surfaceLow,
        border: Border(top: BorderSide(color: CoopleColors.border)),
      ),
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            label: 'Home',
            svgPath: CoopleSvgPaths.home,
            active: activeIndex == 0,
            onTap: () => context.go('/home'),
          ),
          _NavItem(
            label: 'Map',
            svgPath: CoopleSvgPaths.map,
            active: activeIndex == 1,
            onTap: () => context.go('/map'),
          ),
          Semantics(
            button: true,
            label: 'Create meetup',
            child: Transform.translate(
              offset: const Offset(0, -22),
              child: GestureDetector(
                onTap: () => context.push('/create'),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: CoopleColors.pink,
                    shape: BoxShape.circle,
                    border: Border.all(color: CoopleColors.bg, width: 4),
                  ),
                  alignment: Alignment.center,
                  child: const CoopleIcon(
                    svgPath: CoopleSvgPaths.plus,
                    size: 24,
                    color: CoopleColors.bg,
                    strokeWidth: 2.6,
                  ),
                ),
              ),
            ),
          ),
          _NavItem(
            label: 'Meetups',
            svgPath: CoopleSvgPaths.calendar,
            active: activeIndex == 3,
            onTap: () => context.go('/meetups'),
          ),
          _NavItem(
            label: 'Profile',
            svgPath: CoopleSvgPaths.user,
            active: activeIndex == 4,
            onTap: () => context.go('/profile'),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.svgPath,
    required this.active,
    required this.onTap,
  });

  final String label;
  final String svgPath;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? CoopleColors.text : CoopleColors.muted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 56, minHeight: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CoopleIcon(svgPath: svgPath, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

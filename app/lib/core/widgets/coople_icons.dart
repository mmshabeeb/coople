import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/coople_theme.dart';

/// Official brand & in-app icon widgets backed by `assets/icons/*.svg` and `assets/brand/`.
/// Never uses emoji.
class CoopleIcon extends StatelessWidget {
  const CoopleIcon({
    super.key,
    required this.svgPath,
    this.size = 20,
    this.color = CoopleColors.text,
    this.strokeWidth = 2,
  });

  final String svgPath;
  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final asset = CoopleSvgPaths.assetForSvgPath(svgPath);
    if (asset != null) {
      return SvgPicture.asset(
        'assets/icons/$asset.svg',
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
    }

    final hex =
        '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
    final svg =
        '<svg width="$size" height="$size" viewBox="0 0 24 24" fill="none" '
        'stroke="$hex" stroke-width="$strokeWidth" stroke-linecap="round" '
        'stroke-linejoin="round">$svgPath</svg>';
    return SvgPicture.string(svg, width: size, height: size);
  }
}

/// Renders one of the 45 official brand SVG icons in `assets/icons/<name>.svg`.
class CoopleAssetIcon extends StatelessWidget {
  const CoopleAssetIcon({
    super.key,
    required this.name,
    this.size = 20,
    this.color = CoopleColors.text,
  });

  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

/// Interlocking Coople rings brand mark (`assets/brand/icon-mark-transparent-1024.png`).
class CoopleBrandMark extends StatelessWidget {
  const CoopleBrandMark({
    super.key,
    this.size = 28,
    this.monochrome = false,
  });

  final double size;
  final bool monochrome;

  @override
  Widget build(BuildContext context) {
    if (monochrome) {
      return SvgPicture.asset(
        'assets/brand/coople-mark-mono-white.svg',
        width: size,
        height: size,
      );
    }
    return Image.asset(
      'assets/brand/icon-mark-transparent-1024.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

/// Official Coople mark + wordmark header (`assets/brand/coople-wordmark-transparent.png`).
class CoopleWordmark extends StatelessWidget {
  const CoopleWordmark({
    super.key,
    this.height = 24,
    this.showMark = true,
  });

  final double height;
  final bool showMark;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'coople',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showMark) ...[
            CoopleBrandMark(size: height + 2),
            const SizedBox(width: 8),
          ],
          Image.asset(
            'assets/brand/coople-wordmark-transparent.png',
            height: height,
            fit: BoxFit.contain,
            semanticLabel: 'coople',
          ),
        ],
      ),
    );
  }
}

/// Official dark plum Coople banner (`assets/brand/cover-banner.png`).
class CoopleBrandBanner extends StatelessWidget {
  const CoopleBrandBanner({super.key, this.height = 108});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF14071F),
          border: Border.all(color: CoopleColors.border),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Image.asset(
          'assets/brand/cover-banner.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class CoopleSvgPaths {
  const CoopleSvgPaths._();

  static const back = 'asset:back';
  static const pin = 'asset:location';
  static const bell = 'asset:updates';
  static const check = 'asset:check';
  static const lock = 'asset:lock';
  static const phone =
      '<rect x="7" y="2" width="10" height="20" rx="2"/>'
      '<path d="M11 18h2"/>';
  static const home = 'asset:home';
  static const map = 'asset:map';
  static const plus = 'asset:create';
  static const calendar = 'asset:meetups';
  static const user = 'asset:profile';
  static const list = '<path d="M4 6h16M4 12h16M4 18h16"/>';
  static const sliders = 'asset:filter';
  static const star = 'asset:spot-star';

  static String? assetForSvgPath(String path) {
    if (path.startsWith('asset:')) {
      return path.substring(6);
    }
    return null;
  }

  static String vibePath(String iconKey) {
    return switch (iconKey) {
      'coffee' => 'asset:vibe-coffee',
      'walk' => 'asset:vibe-walk',
      'ball' => 'asset:vibe-football',
      'brunch' => 'asset:vibe-brunch',
      'sunset' => 'asset:vibe-sunset',
      'dice' => 'asset:vibe-games',
      'car' => 'asset:vibe-drive',
      'party' => 'asset:vibe-party',
      _ => '<circle cx="12" cy="12" r="7"/>',
    };
  }

  static Color vibeColor(String iconKey) {
    return switch (iconKey) {
      'coffee' => CoopleColors.vibeCoffee,
      'walk' => CoopleColors.vibeWalk,
      'ball' => CoopleColors.vibeFootball,
      'brunch' => CoopleColors.vibeBrunch,
      'sunset' => CoopleColors.vibeSunset,
      'dice' => CoopleColors.vibeGames,
      'car' => CoopleColors.vibeDrive,
      'party' => CoopleColors.vibeParty,
      _ => CoopleColors.peach,
    };
  }
}

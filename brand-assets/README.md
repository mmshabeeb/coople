# Coople brand assets

Made from the Coople logo: plum background `#14071F`, interlocking rings (peach → pink, pink → purple),
cream-peach wordmark (Quicksand Bold), tagline in Outfit. The rings and wordmark are rebuilt as clean
vectors so they stay sharp at every size; check them against the master logo before printing.

## Folders

| Folder | What | Where it goes |
| --- | --- | --- |
| `app-icon/ios/AppIcon-1024.png` | iOS app icon, 1024 × 1024, no transparency | App Store Connect + Xcode (via flutter_launcher_icons) |
| `app-icon/android/play-store-icon-512.png` | Google Play icon, 512 × 512 | Play Console → Store listing |
| `app-icon/android/adaptive/` | Adaptive icon: foreground, background, monochrome (Android 13 themed icons), 432 × 432 | `flutter_launcher_icons` (config below) |
| `app-icon/icon-mark-transparent-1024.png` | Rings only, transparent | Anywhere you need the mark |
| `splash/` | Android 12 splash icon (1152), splash logo (1200 × 400), full splash preview | `flutter_native_splash` (config below) |
| `logo/` | Wordmark and logo with tagline (transparent PNG), logo on dark, mark as SVG (colour + white) | Marketing, website, partner venues |
| `store/google-play/feature-graphic-1024x500.png` | Play feature graphic | Play Console → Store listing |
| `store/google-play/phone-screenshots/` | 5 screenshots, 1080 × 1920 | Play Console |
| `store/app-store-6.7in/` | 5 screenshots, 1290 × 2796 (iPhone 6.7") | App Store Connect |
| `social/` | Instagram post 1080, story 1080 × 1920, link preview 1200 × 630, cover 1500 × 500 | Instagram, WhatsApp/website link previews, X/LinkedIn |
| `web/favicon-512.png` | Rounded favicon | Website |
| `in-app-icons/svg/` | 45 line icons, 24 × 24, 2 px stroke, `currentColor` | `app/assets/icons/`, use with `flutter_svg` |
| `in-app-icons/vibe-colors.json` | Colour for each vibe tile | App theme |

## flutter_launcher_icons (pubspec.yaml)

```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.14.0

flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/brand/AppIcon-1024.png"
  remove_alpha_ios: true
  adaptive_icon_foreground: "assets/brand/ic_launcher_foreground.png"
  adaptive_icon_background: "assets/brand/ic_launcher_background.png"
  adaptive_icon_monochrome: "assets/brand/ic_launcher_monochrome.png"
```
Run `dart run flutter_launcher_icons`.

## flutter_native_splash (pubspec.yaml)

```yaml
dev_dependencies:
  flutter_native_splash: ^2.4.0

flutter_native_splash:
  color: "#14071F"
  image: assets/brand/splash_logo_1200x400.png
  android_12:
    color: "#14071F"
    image: assets/brand/android12_splash_icon_1152.png
```
Run `dart run flutter_native_splash:create`.

## In-app icons in Flutter

```dart
SvgPicture.asset('assets/icons/vibe-coffee.svg',
    width: 24, colorFilter: const ColorFilter.mode(Color(0xFF170A26), BlendMode.srcIn));
```
Vibe tiles: dark icon (`#170A26`) on the vibe colour. Everything else: `#FBEFE8` on dark, `#B8A6C9` when inactive.

## Before you publish

- The store screenshots use the design mock-ups, including placeholders like `[Partner cafe]`. **Replace them with screenshots from the real app** before submitting; stores reject placeholder text.
- Check versions of `flutter_launcher_icons` and `flutter_native_splash` against pub.dev.

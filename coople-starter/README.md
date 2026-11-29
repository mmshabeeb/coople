# Coople Flutter starter (reference only)

Older first draft of the app, written before the Home v2, invites and Request box designs.
It has NOT been compiled.

Do not copy its screens. Reuse these where useful in `app/`:
- `lib/data/repo.dart` — one Dart wrapper per database function (RPC names and params match the SQL)
- `lib/data/models.dart` — row models for the function results
- `lib/services/proximity_service.dart` — Bluetooth token advertise/scan + "very close for 3 seconds"
- `lib/services/voice_service.dart` — LiveKit hold-to-talk with the 20-second cap
- `lib/services/location_service.dart` — position + Calicut fallback
- `lib/app/theme.dart` — colours and fonts
- `lib/app/router.dart` — auth/onboarding redirect pattern

Check every package version against what `flutter pub add` resolves today.

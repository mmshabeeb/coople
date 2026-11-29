# Reply to Antigravity: answers before Phase 1

Plan approved, with the decisions below. Follow them; ask only if something here conflicts with the code.

## 1. Starter app
- Keep your fresh Flutter project in `app/`. Do not restart it.
- The old starter is now in `coople-starter/` (reference only, not compiled). Port `lib/data/repo.dart`, `lib/data/models.dart` and the three files in `lib/services/` into `app/`, then fix them until `flutter analyze` is clean. Do not copy its screens; build screens from `coople-ui/`.
- Ignore the legacy prototype in git history (`coople_mobile/`, `coople_backend/`, `Coople Web/`). Do not reuse anything from it.

## 2. Supabase and testing
- Phase 1: build and test with `--dart-define` placeholders first. I will create the Supabase project (Mumbai region) and give you the URL and anon key in `.env` (never committed) before the login test.
- Database tests: the files in `coople-database/tests/` are written for **plain PostgreSQL 16 + PostGIS**, not for a Supabase instance (`00_supabase_stub.sql` creates the `auth` schema and roles itself). Run them in Docker with the `postgis/postgis:16-3.4` image, in this order: stub → migrations 0001, 0003, 0004 → seed → tests 10, 20, 30. Skip 0002 (pg_cron) locally.
- Tooling on Windows: install Docker Desktop and the Supabase CLI with Scoop (`scoop install supabase`). If PowerShell blocks `npx.ps1`, call `npx.cmd` instead. Tell me if anything needs admin rights.
- Any SQL change: add a scenario to the tests and show me all test results passing.

## 3. Open decisions
- Keep these configurable through a new `app_settings` table (key, value), read by the database functions, not hard-coded in Dart: deposit amount (default 99), group size cap (default 5), invite limits (3 open / 10 a day), talk timer minutes (5 for 1+1, 15 for groups).
- **Group cap: 5+5 for launch.** Change `seed.sql` so no vibe allows more than 5 (Football 3–5, Weekend party 3–5) and make `create_meetup()` also check the `app_settings` cap. Add a test.
- KYC vendor: build behind one interface in Phase 4 (an edge function that receives the vendor result and sets `verified_at`). I'll choose DigiLocker vs HyperVerge/IDfy before Phase 4.

## 4. The gaps you found
- **Discovery filters:** in Phase 2, extend `feed_meetups()` and `map_venues()` with optional params: date from/to, time of day, format (1+1 / small group 2–4 / big group 5), partner venues only, minimum host score, zero no-shows. Add tests. Keep "Seats for me" on by default.
- **Spot alerts:** in Phase 6, add alert preferences to `favourite_spots` (formats, morning/evening) and an `alert_log` table enforcing max 3 alerts a day per person, only when a seat is open for their gender. Add tests.
- **Arrival photo:** one photo is intended, but it must be the **verified** one. In Phase 5 change `arrived_members()` to return the photo that matched the selfie (`order by selfie_matched desc, position`). Add a test.
- **Later backend pieces** (KYC, Razorpay, photo-url, FCM, safety tables, My meetups queries, admin): expected. Build each in its own phase as planned, with tests, following the same rule: logic in SQL, the app only calls functions.

## 5. Reminders
- Never move a rule into Dart. If you are tempted to, change the SQL instead and tell me.
- Do not build anything from the "Old v1" screens.
- Stop after Phase 1 and show me: `flutter analyze` output, the app running on an Android emulator (login → onboarding), and the database test results.

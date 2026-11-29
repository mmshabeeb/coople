# Coople — database (Supabase)

The rules of Coople live here, not in the app. Build the app on top of these functions.

| File | What it is |
| --- | --- |
| `migrations/20261129000001_core.sql` | Tables, Row Level Security, all database functions, realtime |
| `migrations/20261129000002_cron.sql` | Every-minute job: no-shows, unpaid seat offers, expiring invites, releasing results (needs pg_cron) |
| `migrations/20261129000003_invites.sql` | Find your Coople (host search + invites), blocks, Request box |
| `migrations/20261129000004_home.sql` | Home vibe tiles: counts this week, "New" under 3 |
| `seed.sql` | Vibes, interests, prompts, preset messages, Calicut venues (names and map points are PLACEHOLDERS) |
| `coople_full.sql` | All migrations + seed in one, for pasting into the SQL editor |
| `tests/00_supabase_stub.sql` | Local stand-in for Supabase auth and roles (testing only, never run on Supabase) |
| `tests/10_scenarios.sql` | 62 scenario checks; ends with `ALL SCENARIOS PASSED` |
| `tests/20_invites.sql` | 22 invite checks (run after 10); ends with `ALL INVITE SCENARIOS PASSED` |
| `tests/30_home.sql` | 3 Home checks (run after 20) |
| `functions/voice-token/index.ts` | Edge function: LiveKit voice token, only while `can_tap_talk()` is true |

## Set up on Supabase
1. New project, Mumbai region. Database → Extensions: enable `postgis` and `pg_cron`.
2. Run `coople_full.sql` (or the migrations then `seed.sql` with `supabase db push`).
3. Auth → Phone provider with an SMS service.
4. Storage: private bucket `photos`.
5. `supabase functions deploy voice-token` and set `LIVEKIT_URL`, `LIVEKIT_API_KEY`, `LIVEKIT_API_SECRET`.

## Run the tests locally (PostgreSQL 16 + PostGIS)
```bash
createdb coople
psql -d coople -c "create publication supabase_realtime"
psql -d coople -f tests/00_supabase_stub.sql
psql -d coople -f migrations/20261129000001_core.sql
psql -d coople -f migrations/20261129000003_invites.sql
psql -d coople -f migrations/20261129000004_home.sql
psql -d coople -f seed.sql
psql -d coople -f tests/10_scenarios.sql
psql -d coople -f tests/20_invites.sql
psql -d coople -f tests/30_home.sql
```
Add a scenario to `tests/10_scenarios.sql` for every rule you change.

## Function list
See section 11 of `COOPLE_SPEC.md`. Functions raise plain-English errors (e.g. "Verify your selfie and ID first"); show them to the user as they are.

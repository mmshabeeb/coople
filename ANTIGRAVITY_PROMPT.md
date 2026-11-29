# Coople — prompts for Antigravity

Put these in one workspace before you start:
- `COOPLE_SPEC.md`
- `coople-database/` (unzipped)
- `coople-ui/` (unzipped)
- `app/` from `coople-v0.1.zip` (Flutter starter)

Use **Planning mode**. Paste the main prompt first. Then use the phase prompts one at a time.

---

## Main prompt (paste first)

```
You are building Coople, a meet-first, match-later dating app for Android and iOS, launching in Calicut, Kerala.

FILES IN THIS WORKSPACE
- COOPLE_SPEC.md: product rules, flows, function list, build order. Read it fully first.
- coople-database/: Supabase SQL. Migrations, seed, edge function, tests (87 checks). This is the source of truth for all rules.
- coople-ui/: clickable HTML mock-ups of every screen (open index.html), screenshots, UI_GUIDE.md with colours, fonts, icons and a screen list.
- app/: a Flutter starter (login, onboarding, feed, map, meetup, Tap & Talk). It is OLDER than the UI pack: reuse its setup, services and repo layer, but build screens from coople-ui.

ORDER OF TRUTH when things disagree: 1) coople-database  2) COOPLE_SPEC.md  3) coople-ui  4) app/ starter. Tell me about any conflict instead of guessing.

STACK
Flutter (Riverpod, go_router, google_maps_flutter, geolocator, flutter_blue_plus, flutter_ble_peripheral, livekit_client, mobile_scanner, qr_flutter), Supabase (Postgres + PostGIS, phone OTP auth, Realtime, Storage, Edge Functions in TypeScript), Razorpay for deposits, FCM for push. Admin panel later in Next.js.

RULES YOU MUST NOT BREAK
1. All business rules live in the database. The app only calls the Postgres functions listed in COOPLE_SPEC.md section 11 (create_meetup, request_seat, send_invite, respond_invite, request_box, tap_met, set_decision, my_results, etc.). Never compute seats, the men/women ratio, name masking, matching or result timing in Dart.
2. Every meetup is N men + N women. Only the database confirms seats.
3. Names before a mutual Connect come masked from the server (Neh***). Never request or show full names, surnames or phone numbers earlier.
4. No photos before arrival at the venue (150 m). No text chat, DM or call before "We've met": only preset updates with preset replies.
5. Connect or Pass is private; results only after both people leave the venue or 1 hour passes.
6. Show database error messages to the user as they are (they are written in plain English).
7. If a rule must change, change the SQL, add a scenario to coople-database/tests, run all tests, and show me the result. Never weaken a rule in the app instead.

UI
- Build screens from coople-ui/screens and UI_GUIDE.md: same layout, copy, states and colours. Phone frame 390 x 844.
- Fonts: Outfit (headings), Inter (body). Use the line icons from UI_GUIDE.md, never emoji.
- Men vs women always shown with a label plus colour, never colour alone. Touch targets 44 px or more.
- Text in [square brackets] is a placeholder (venues, deposit amount, coupon offers). Keep it configurable; do not invent values.
- Do NOT build anything from the "Old v1" screens.

SECRETS
Never hard-code keys. Supabase URL and anon key via --dart-define; LiveKit, Razorpay and KYC keys only in Supabase secrets.

HOW TO WORK
- First, produce an implementation plan and task list for the whole build following COOPLE_SPEC.md section 12, and wait for my approval.
- Then work one phase at a time. At the end of each phase: run flutter analyze and tests, run the database tests if SQL changed, list what is done, what is not, and anything you assumed. Stop and wait for me before the next phase.
- Keep changes small and readable. Write widget tests for each screen's main states.
```

---

## Phase prompts (one at a time, after approving the plan)

**Phase 1: foundation**
```
Phase 1: set up the Supabase project files (migrations in order 0001, 0002, 0003, 0004, then seed), get the Flutter app compiling with flutter analyze clean, connect to Supabase with --dart-define, phone OTP login, and the onboarding flow (OnbBasics, OnbVibes, OnbSpots) saving through the database. Show me the app running on an Android emulator.
```

**Phase 2: home and discovery**
```
Phase 2: build Home (Home_Fresh, Home_Booked, Home_DayOf as one screen whose top card changes with state), using feed_meetups and vibe_week_counts. Then the map (MapExplore, MapFilters, MapSpot, MapAlerts) using map_venues, with venue pins only, never people. "Seats for me" is on by default.
```

**Phase 3: creating and joining**
```
Phase 3: CreatePick, the 1+1 flow (One_Create, One_Host, One_Join), the group flow (Grp_Create, Grp_Host, Grp_Join), Find your Coople (One_Find) and the Request box (Inbox) using request_box. Include the Open to invites switch in Safety. Use Supabase Realtime so seat counts and the Request box update live.
```

**Phase 4: trust and money**
```
Phase 4: selfie + ID verification through a KYC vendor edge function that sets verified_at (service role only), Razorpay deposits with a webhook edge function that calls confirm_seat() and handles refunds, and photo upload to a private bucket with a photo-url edge function returning signed links.
```

**Phase 5: at the venue**
```
Phase 5: One_DayOf, TapTalk (1+1) and Grp_TapTalk, Grp_Timer, Pick, Grp_Results: arrival via record_arrival, Tap & Talk voice through the voice-token edge function and LiveKit (hold to talk, 20-second cap), Bluetooth closeness with tokens from issue_proximity_token, We've met via tap_met with QR fallback, the talk timer, Connect or Pass, leaving via inside_venue/record_leave, results and coupon via my_results. Give me a test build I can try on two real phones (one iPhone, one Android).
```

**Phase 6: after and around**
```
Phase 6: chat after a mutual Connect, ratings, report flow, Safety centre, My meetups, push notifications (arrival, seat offer, accepted, spot alerts, cut-off, results) and the background geofence for arrival alerts (ask for "location always" only when someone joins their first meetup).
```

**Phase 7: admin**
```
Phase 7: a Next.js admin panel on the same Supabase project: vibes, venues and meeting spots on a map, preset messages, partner offers, verification queue, reports queue (urgent first), meetups list with force-cancel and refund, and metrics (fill rate, men:women signups, no-show rate, match rate).
```

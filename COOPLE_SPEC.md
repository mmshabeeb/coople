# Coople — Product and Build Spec

Version 1.3 · 29 Nov 2026 · Owner: Shabeeb Muhammed

Coople is a meet-first, match-later app. People join a real-world meetup built around a
**vibe** at an approved **spot**. Every meetup has an **equal number of men and women**.
They only choose each other after meeting in person.

Companion files:
- `coople-database` — Supabase SQL (schema, rules, functions, seed, tests). **The source of truth for rules.**
- `coople-ui` — clickable mock-ups of every screen, screenshots and a UI guide.

---

## 1. Product basics

- **Promise:** no swiping, no texting strangers. Meet in person first, in a public place.
- **Tagline:** Meet Your Coople.
- **Launch:** Calicut only, then Kochi. Marketed as social meetups with a dating outcome.
- **Users (v1):** verified adults 18+, men and women only.
- **Platforms:** Android and iOS (Flutter). Admin panel on the web (Next.js).

## 2. The ratio rule

Every meetup is **N men + N women**. The host takes one seat of their own gender.

| Format | Created by | Men seats open | Women seats open |
| --- | --- | --- | --- |
| 1+1 private | Man | 0 | 1 |
| 1+1 private | Woman | 1 | 0 |
| 2+2 | Man | 1 | 2 |
| 3+3 | Woman | 3 | 2 |
| 5+5 | Man | 4 | 5 |

- Formula: own gender N − 1 open, other gender N open.
- People can only take a seat of their **verified** gender.
- The database confirms seats under a row lock, so the ratio can never be broken, even when two people pay at the same moment.
- **Cut-off:** 3 hours before the start the ratio must be full. 1+1: cancelled, no penalty. Group: the host shrinks to a smaller even size or cancels, no penalty.

## 3. Two flows: 1+1 and group

| Step | 1+1 private | Group (2+2 up to 10+10; launch cap 5+5 suggested) |
| --- | --- | --- |
| Vibes | Coffee, morning walk, brunch, sunset, night drive | Walks, football, board games, brunch, sunset, parties |
| Joining | Host sees requests (masked name, age, shared vibes, record) and accepts one; others go to the waitlist | Host approves per gender, or auto-accepts verified people; each gender has its own waitlist |
| Deposit | Refundable, paid within 15 minutes of acceptance | Same |
| At the venue | Two photos, one voice channel | Photos of everyone who has arrived, one group voice channel |
| We've met | Both tap + Bluetooth or QR proof | Each person taps once with at least one member |
| Talk timer | 5 minutes once both are checked in | 15 minutes once everyone is checked in; no-shows dropped at start + 30 min |
| Connect or Pass | One choice | One choice per person of the other gender; untapped = pass |
| Results | Match or "No match this time" | Mutual matches only |

## 4. Creating a meetup

1. Choose 1+1 or group.
2. Pick a **vibe** (admin list). Each vibe has allowed venue types, sizes and a time window.
3. Pick a **spot**: an approved venue matching the vibe, plus a meeting spot inside it ("Lighthouse gate").
4. Pick date and time inside the vibe's window, 4 hours to 14 days ahead.
5. Pick size (group only), age range, and "I approve each request" or "auto-accept verified".
6. Optional note, 140 characters, no contact details.

Limits: host up to 2 upcoming meetups; hold up to 3 seats. Verified users only.

Starter vibes: Coffee (cafe, 1+1–3+3, 7 AM–10 PM), Morning walk (beach/park, 1+1–5+5, 5:30–8:30 AM),
Football (turf, 3+3–7+7), Sunday brunch (restaurant, 1+1–4+4, 9:30 AM–2 PM), Night drive
(fixed public start point, 1+1–3+3, 7–11 PM), Weekend party (partner venue, 3+3–10+10),
Board games (cafe, 2+2–4+4), Beach sunset (beach, 1+1–5+5, 4:30–7 PM).

## 5. Joining, waitlist, cancelling

- Seat states: requested → approved (15 minutes to pay) → confirmed. Full → waitlisted.
- A freed seat goes to the first waitlisted person of that gender, who gets 15 minutes to pay. Unpaid offers go back to the waitlist.
- Cancel 12+ hours before: refund. Under 12 hours: deposit kept + 1 strike. No-show: deposit kept + 2 strikes.
- 3 strikes in 60 days = 30-day pause from joining.

## 5a. Find your Coople (host invites, 1+1 only)

Besides waiting for requests, a 1+1 host can search for people who fit the meetup and invite them.

- **Who appears:** only people who switched on **Open to invites** (off by default), verified, other gender, inside the meetup's age range, who share the meetup's vibe or follow its spot, and whose travel distance covers the venue.
- **Never shown:** people living within 1 km of the host, anyone who blocked or reported the host (or was blocked/reported by them), people already in the meetup.
- **What the host sees:** masked name, age, record (meetups, no-shows, host score), shared vibes, "follows this spot", "free then", shared interests, a fit score. **No photos.**
- **Limits:** 3 open invites per meetup, 10 invites a day. Invites carry **no message**.
- **Who can invite:** verified, 0 strikes, attended at least 1 meetup, no open report. 15+ declines in 7 days pauses invites.
- **Answering:** Accept = same path as an accepted request: 15 minutes to pay the deposit, then confirmed. Requests and invites run side by side; whoever pays first gets the seat. When the seat closes, other open invites expire automatically.
- **Decline is private:** the host only sees "Not available". Invites expire at the meetup cut-off.

## 5b. Request box

One place for everything waiting for an answer, opened from the bell on the home screen.

| Tab | Shows | Actions |
| --- | --- | --- |
| Invites | Invites I received, plus any seat waiting for my deposit | Accept · Decline · Pay and confirm |
| Requests | Requests to meetups I host | Accept · Decline · Find your Coople |
| Sent | Invites I sent: Waiting / Not available / Accepted / Expired | Cancel a waiting invite |
| Updates | Arrival alerts, spot alerts, results, cut-off warnings | Open the related screen |

## 6. Before meeting: no chat, preset updates only

- There is **no text chat, DM or call** before "We've met".
- Confirmed members can send **preset messages** to the whole meetup and reply with **preset replies**.
- Same message at most once per 10 minutes per person. "Need to cancel" runs the cancel rules.
- Host-only: "Meeting spot moved" (approved spots only) and "See you tomorrow".

| Message | Who | Allowed replies |
| --- | --- | --- |
| On my way | Anyone | See you soon |
| Running 5 / 10 / 15 min late | Anyone | No problem · I'm here already · Running late too |
| I'm here | Anyone, inside the venue zone | On my way · See you soon |
| Can't find the meeting spot | Anyone, inside the venue zone | Near the entrance · Look for the signal colour · Use Tap & Talk |
| Meeting spot moved | Host | Got it |
| See you tomorrow | Host | Count me in |
| Need to cancel | Anyone | — (runs cancel flow) |

## 7. At the venue

1. **Arrival alert.** A 150 m geofence around the venue is live from 30 minutes before the start. Arriving tells the others "Neh\*\*\* has arrived". No GPS positions are shared.
2. **Tap & Talk opens at once** with the verified photos and masked names of everyone who has arrived. Hold-to-talk voice over mobile data (LiveKit), 20 seconds per message, not recorded, no text. Bluetooth closeness meter (Far / Nearby / Very close), meeting spot, group signal colour, mute and report.
3. **We've met.** Tapped by each person. Proof: the other phone's Bluetooth token heard "very close" for 3 seconds (about 5 m), or a QR scan. This is the check-in. Tap & Talk and location tracking stop.
4. **Talk timer.** 5 minutes (1+1) or 15 minutes (group) on every phone, starting once everyone is checked in. The meetup carries on after it.
5. **Connect or Pass.** Private. Other gender only. Changeable until results.
6. **Results** arrive when **both** people have left the venue zone, or 1 hour after the timer ends. A one-sided Connect shows only "No match this time".
7. **Mutual Connect:** chat opens, full first name and profile open, and the pair gets **one shared coupon** from a partner venue (valid 30 days, both must check in to use it). Coupons are paid by partner venues.
8. **Late / no-show:** not arrived 20 minutes after start = late; 30 minutes = no-show + 2 strikes.

Why results wait until both leave: so nobody sees a "Pass" while still sitting with the other person.

## 8. Profile and onboarding

Onboarding (about 3 minutes): phone OTP → basics (first name, date of birth 18+, gender, home
area, languages, here for: new friends / dating / serious / not sure) → photos (3–6) →
vibes (5+) → favourite spots (2+, with alerts) → free times → selfie + ID verification.

Optional later: interests (hobbies, food, music, sports, movies, travel), 3 prompts (150 chars),
job, height, diet, drinking, smoking, religion (optional, never a filter in v1), travel distance.

| Stage | Name shown | Visible |
| --- | --- | --- |
| Before meeting | Neh\*\*\* | Age, verified badge, top 5 vibes, host score. No photos |
| Inside the venue zone | Neh\*\*\* | Verified photos |
| After mutual Connect | Neha | Full profile and chat |
| Never | — | Phone number, surname, exact location |

- **Masking:** first 3 letters + \*\*\*; names of 3 letters or fewer show 2 letters (Ali → Al\*\*\*). Done on the server.
- **Contact filter:** phone numbers, emails, @handles, links and "insta/snap/whatsapp/telegram" are blocked in names, prompts, job title and meetup notes.
- Gender and date of birth are locked after verification.

## 9. Discovery: list and map

- **Home feed** ranks meetups by shared vibes, favourite spots, distance, then time.
- **Map** shows venue pins only (never people). Pin colour = vibe; number = meetups matching filters; star = followed spot.
- **Quick filters:** Today / Tomorrow / Weekend · All formats / 1+1 / Groups · My spots · Seats for me (on by default) · vibe row.
- **All filters:** date, time of day, vibes, format (1+1, small 2+2–4+4, big 5+5+), my spots, partner venues, seats for me, distance 2/5/10/15 km, host (4.5+ score, 0 no-shows, age range).
- **Spot page:** meeting spots, follow + alerts, meetups by day with seats left by gender, "Host a meetup here".
- **Spot alerts:** per spot: any format / 1+1 only / groups only / mornings / evenings. Only when a seat is open for your gender. Max 3 per day.

## 9a. Home screen

The app opens on Home. The top card changes with the user's situation; everything below stays in the same order so it is easy to learn.

1. **What matters now:** no plans → "Find a seat" / "Host one"; booked → next meetup (time, spot, masked partner, updates); meetup today → countdown, ready check (location, Bluetooth, battery), "I'm heading there".
2. **Needs your answer:** invites, requests and deposits waiting → opens the Request box.
3. **What's your vibe today?** 8 vibe tiles (line icon on the vibe colour) with this week's counts; tapping one filters the next row. Counts under 3 show **New**, never "1 this week" (`vibe_week_counts()`).
4. **Seats open for you:** soonest meetups with a seat for the user's gender, 1+1 and groups.
5. **Your spots:** followed spots with this week's meetup counts.
6. **Host in one tap:** pre-filled suggestions (the user's spot, a usual time). A "popular" suggestion only appears when 3+ meetups of that vibe are planned there.
7. **Your record:** meetups attended and no-shows; "Reliable" badge. Hosts see this, which pushes people to show up.

Not on Home on purpose: profiles of people, "who viewed you", endless scrolling.

## 10. Safety

- Selfie liveness + government ID (DigiLocker or a KYC vendor). Store only the result.
- Public, approved venues only. Never a home address.
- Share live trip with a trusted contact; SOS calls the contact and 112 and alerts the safety team; "I'm safe" check after the meetup.
- Report from any screen. Urgent reports reviewed by a person within 1 hour. 2 separate safety reports = paused pending review.
- India DPDP Act 2023 consent and privacy policy; grievance officer in the app.

## 11. Architecture

| Part | Choice |
| --- | --- |
| App | Flutter, Riverpod, go_router, google_maps_flutter, geolocator |
| Backend | Supabase (Postgres + PostGIS, Auth with phone OTP, Realtime, Storage, Edge Functions), Mumbai region |
| Rules | Postgres functions with `security definer`; Row Level Security on every table |
| Voice | LiveKit rooms per meetup; token from the `voice-token` edge function, only while `can_tap_talk()` is true |
| Bluetooth | `flutter_blue_plus` (scan) + `flutter_ble_peripheral` (advertise); token advertised as a service UUID |
| QR fallback | `mobile_scanner` + `qr_flutter`; QR tokens expire in 2 minutes |
| Payments | Razorpay; webhook (service role) calls `confirm_seat()` and handles refunds |
| Jobs | pg_cron every minute: `run_minute_jobs()` (no-shows, unpaid offers, results) |
| Push | FCM via edge functions |
| Admin | Next.js on the same Supabase project |

### Database functions the app calls

| Function | Used by |
| --- | --- |
| `create_meetup(vibe, venue, spot, starts_at, size, note, approve_each, min_age, max_age)` | Create screens |
| `request_seat(meetup)`, `host_decide_seat(seat, approve)`, `cancel_my_seat(meetup)` | Join / host screens |
| `cancel_meetup(meetup)`, `shrink_meetup(meetup, new_size)` | Host dashboard, cut-off |
| `feed_meetups(lat, lng, radius_km, vibe, seats_for_me, limit)` | Home feed |
| `map_venues(min_lng, min_lat, max_lng, max_lat, vibe, only_my_spots)` | Map |
| `public_profile(user)`, `match_profile(other)` | Profiles (masked / matched) |
| `send_update(meetup, code, reply_to)`, `meetup_updates_feed(meetup)` | Preset updates |
| `record_arrival(meetup, lat, lng)`, `inside_venue(...)`, `arrived_members(meetup)`, `can_tap_talk(meetup)` | At the venue |
| `issue_proximity_token(meetup, 'ble'/'qr')`, `tap_met(meetup, other_token)` | We've met |
| `talk_timer(meetup)`, `set_decision(meetup, to_user, connect/pass)` | Timer, Connect or Pass |
| `record_leave(meetup)`, `my_results(meetup)` | Results, coupon |
| `find_coople(meetup)`, `send_invite(meetup, user)`, `cancel_invite(invite)`, `respond_invite(invite, accept)` | Find your Coople, invites |
| `request_box()` | Request box (invites, requests, deposits, sent) |
| `vibe_week_counts(lat, lng, radius_km)` | Home vibe tiles |
| Service role only: `confirm_seat`, `promote_waitlist`, `close_arrivals`, `process_results`, `add_strike` | Payments webhook, cron |

## 12. What exists and what to build

**Done**
- Database: schema, RLS, all functions above (incl. invites and Request box), seed, cron job. 87 scenario checks pass locally.
- Flutter starter (separate `coople-v0.1.zip`): login, onboarding, feed, map, meetup + presets, Tap & Talk flow. Not yet compiled.
- UI mock-ups for every screen (`coople-ui`).

**Build order**
1. Get the Flutter starter compiling; connect to a Supabase project.
2. Create flows: 1+1 and group (`One_Create`, `Grp_Create`), host screens (`One_Host`, `Grp_Host`), Find your Coople (`One_Find`) and the Request box (`Inbox`).
3. Selfie + ID verification (KYC vendor → edge function sets `verified_at`).
4. Razorpay deposits + webhook → `confirm_seat()`; refunds.
5. Photo upload to a private bucket + `photo-url` edge function for signed links.
6. Push notifications: arrival, seat offer, accepted, spot alerts, cut-off, results.
7. Background geofence for arrival ("location always", asked when joining a first meetup).
8. Group screens at the venue (`Grp_TapTalk`, `Grp_Timer`, `Pick`, `Grp_Results`).
9. Map: explore, filters, spot page, alerts.
10. Chat, ratings, report flow, safety centre, My meetups, notifications list.
11. Admin panel: vibes, venues + meeting spots, presets, offers, reports, verification queue, metrics.

**Acceptance checks (must pass before beta)**
- Two people paying for the last seat at once: one confirmed, one waitlisted.
- A modified app cannot read full names, photos or chat before the rules allow.
- No match row exists while either person is still inside the venue zone (before the 1-hour release).
- Bluetooth "We've met" works iPhone ↔ Android at a real cafe and on the beach; QR fallback always works.
- Hold-to-talk: press, talk, release sends; 20-second cap stops the mic.
- Find your Coople never returns photos, full names, people who opted out, blocked/reported pairs or neighbours within 1 km.

## 13. Open decisions

- Deposit amount (suggested ₹99–₹199) and where forfeited deposits go.
- Do men pay a small fee to host or to request a seat, while women stay free?
- Shrinking a group: drop the newest people of both genders (recommended), not only the last to confirm.
- Launch group cap at 5+5 (recommended); bigger parties only with partner venues.
- Same-gender groups and LGBTQ+ users: out of scope for v1, revisit after launch.
- KYC vendor: DigiLocker direct vs HyperVerge / IDfy.

## 14. Biggest risks

| Risk | Mitigation |
| --- | --- |
| Too few women; men's meetups sit empty | Cap open meetups per man; rank women-hosted meetups first; "Seats for me" on by default; seed women hosts and partner events before launch |
| Fake gender to get seats | ID + liveness; gender locked |
| No-shows break the ratio | Deposit, strikes, gender waitlists |
| Safety incident | Public spots only, SOS, live trip, fast human review |
| Empty map in Calicut | 20–30 partner venues and weekly Coople-run meetups at launch |
| Bluetooth unreliable | QR fallback; tune thresholds on real phones early |

# Coople — UI guide for developers

These are clickable HTML mock-ups of every Coople screen. They show layout, copy, states and
behaviour. Build the real screens in **Flutter**; do not ship this HTML.

- `index.html` — all screens grouped by flow, with thumbnails. Open it in a browser.
- `screens/*.dc.html` — one file per screen. Open directly; `support.js` renders it.
  Each file has the markup at the top and a small `Component` class at the bottom
  (`renderVals()`) holding that screen's sample data and logic.
- `screenshots/*.png` — a picture of each screen (2× retina, 390 × 844 phone frame).

## Design tokens

| Token | Value | Use |
| --- | --- | --- |
| bg | `#170A26` | Screen background |
| surface | `#24123A` | Cards, chips, inputs |
| surfaceLow | `#1B0E2D` | Bottom bars, inner boxes |
| border | `#3A2352` | Card and chip borders, dividers |
| text | `#FBEFE8` | Main text |
| muted | `#B8A6C9` | Secondary text, labels |
| pink (primary) | `#F0508A` | Main buttons, selected chips, Connect |
| peach | `#F7B58F` | Women's seats, kickers, coupons |
| lavender | `#B79CFF` | Men's seats |
| green | `#7EE0B0` | Verified, arrived, success |
| danger | `#FF6B6B` on `#3A1420` | SOS |
| selected card | border `2px #F0508A`, bg `#2E1442` | Picked option |

Type: headings **Outfit** 600–700 (24 px screen titles, 17 px section titles);
body **Inter** 13–16 px; labels 12 px uppercase, letter-spacing 0.4 px.
Radius: cards 16, buttons 14, chips full pill. Touch targets ≥ 44 px.
Men vs women is always shown with **label + colour** (never colour alone).

## Screen inventory

### Home (v2) — the app opens here
| File | Screen | Key behaviour |
| --- | --- | --- |
| `Home_Fresh` / `Home_Booked` / `Home_DayOf` | Home in 3 states | Top card changes with the user's situation (no plans → "Find a seat / Host one"; booked → next meetup; today → countdown, ready check, "I'm heading there"). Then: Needs your answer (→ Request box), What's your vibe today (tap filters the seats row), Seats open for you, Your spots, Host in one tap (pre-filled), Your record. Replaces `Main`. |

### 1+1 flow
| File | Screen | Key behaviour |
| --- | --- | --- |
| `CreatePick` | 1+1 or group? | Entry from the + button |
| `One_Create` | Create 1+1 | Only 1+1 vibes; spots and time slots depend on vibe; "you take the man's seat, 1 woman's seat opens" |
| `One_Host` | Host picks who joins | Requests show masked name, age, shared vibes, record; Accept one → rest auto-waitlisted; cut-off notice |
| `One_Join` | Joiner seat status | Request → accepted → deposit (15-min hold) → confirmed |
| `One_Find` | Find your Coople (host) | Search people who fit this 1+1 (no photos, masked); fit score, tags; invite up to 3; Waiting / Not available / Cancel |
| `One_DayOf` | Day of | Spot, ready check (location, Bluetooth, mic, battery), preset update, arrival alert → Tap & Talk |
| `TapTalk` | Tap & Talk → met → timer → Connect | Photos at 150 m, hold-to-talk, both tap We've met, 5-min live countdown, Connect/Pass, results after leaving, coupon |

### Group flow
| File | Screen | Key behaviour |
| --- | --- | --- |
| `Grp_Create` | Create group | Size stepper limited by vibe; live seat picture of the slot formula |
| `Grp_Host` | Host dashboard | Seats per gender (confirmed / paying / open), requests by gender, cut-off: shrink or cancel |
| `Grp_Join` | Join or waitlist | Masked member list; man sees "request last seat", woman sees "join waitlist" |
| `Grp_TapTalk` | Group Tap & Talk | Arrived members' photos with closeness, group voice channel, "We've met the group" |
| `Grp_Timer` | Check-in + timer | Waits for all; no-shows dropped at start + 30 min; 15-min timer |
| `Pick` | Connect or Pass (group) | Tap everyone to connect; untapped = pass |
| `Grp_Results` | Results | Mutual matches only, coupon, rating, report link |

### Map and discovery
| File | Screen | Key behaviour |
| --- | --- | --- |
| `MapExplore` | Explore scheduled meetups | Today/Tomorrow/Weekend, format, My spots, Seats for me, vibe row; pins and cards filter live; tap a pin to narrow |
| `MapFilters` | All filters | When, time of day, vibes, format, spots, distance, host; "Show N meetups" |
| `MapSpot` | Spot page | Meeting spots, follow + alerts, meetups by day, host here |
| `MapAlerts` | My spots + alerts | Per-spot alert types, recent alerts |

### Core, onboarding and account
| File | Screen |
| --- | --- |
| `Meetup` | Meetup details + preset updates panel (preset messages and preset replies only) |
| `Chat` | Chat after a mutual Connect |
| `OnbBasics`, `OnbVibes`, `OnbSpots` | Onboarding: basics (masked-name note), vibes (5+) and interests, favourite spots (2+) and free times |
| `Verify` | Selfie + ID verification |
| `Profile` | My profile with Edit / Before meeting / After match preview |
| `MyMeetups` | Upcoming / Hosting / Waitlist / Past |
| `Inbox` | Request box: Invites (accept, decline, pay deposit), Requests (accept/decline), Sent (statuses), Updates (alerts). Opened from the home bell |
| `Safety` | Open to invites switch, trusted contact, live trip, "I'm safe" check, record, how reports work, SOS test |

## Vibe icons

Line icons, 24 × 24 grid, 2 px stroke, round caps, dark (`#170A26`) on the vibe colour. The SVG paths are in `Home_Fresh.dc.html` (`ICON` in the script). Coffee `#F7B58F`, Walk `#7EE0B0`, Football `#B79CFF`, Brunch `#F0508A`, Sunset `#FF9F6B`, Games `#8FD3FF`, Drive `#C6B5FF`, Party `#FFD166`. Reuse the same icon and colour everywhere a vibe appears (tiles, map pins, cards).

## Counts

Never show a count under 3 ("1 this week" makes the app look empty): show **New** instead. The database function `vibe_week_counts()` already returns this label.

## Old screens

The old v1 screens (home feed, create, venue, live meetup, map, notifications) are **not** in this pack. Every link points to the current screens.

## Rules every screen must respect

- Names before a mutual Connect: masked by the server (Neha → Neh\*\*\*, Ali → Al\*\*\*). Never show a phone number.
- No photos before arrival at the venue (150 m). No typing before "We've met": preset updates only.
- Text in `[square brackets]` (venue names, deposit amount, coupon offer) is a placeholder.
- Every action the screens show maps to a database function in `coople-database` (see its README).

-- Coople core schema
-- Meet first, match later. Every meetup is N men + N women, enforced here, not in the app.
-- Rules match "Coople — Product Spec v1".

set search_path = public, extensions;

create extension if not exists postgis with schema extensions;
create extension if not exists pgcrypto with schema extensions;

-- ---------------------------------------------------------------------------
-- Types
-- ---------------------------------------------------------------------------
create type gender_t      as enum ('man', 'woman');
create type intent_t      as enum ('friends', 'dating', 'serious', 'not_sure');
create type meetup_status as enum ('open', 'full', 'cancelled', 'done');
create type seat_state    as enum ('requested', 'approved', 'confirmed', 'waitlisted', 'declined', 'cancelled', 'no_show');
create type decision_t    as enum ('connect', 'pass');
create type sender_role_t as enum ('anyone', 'host');

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- "Neha" -> "Neh***", "Ali" -> "Al***". Full names never leave the server before a mutual Connect.
create or replace function mask_name(p_name text) returns text
language sql immutable as $$
  select case
    when p_name is null or length(p_name) = 0 then '***'
    when length(p_name) <= 3 then left(p_name, 2) || '***'
    else left(p_name, 3) || '***'
  end
$$;

-- Blocks phone numbers, emails, social handles and links in user-written text.
create or replace function contains_contact_info(p_text text) returns boolean
language sql immutable as $$
  select p_text is not null and (
       p_text ~ '\d[\d\s\-\.]{7,}\d'                       -- phone-like digit runs
    or p_text ~* '[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}'   -- email
    or p_text ~* '(^|\s)@[a-z0-9._]{3,}'                   -- @handle
    or p_text ~* '(https?://|www\.|\.com\b|\.in\b)'        -- links
    or p_text ~* '\m(insta|instagram|snap|snapchat|whatsapp|telegram|wa\.me)\M'
  )
$$;

create or replace function age_years(p_dob date) returns int
language sql stable as $$ select date_part('year', age(current_date, p_dob))::int $$;

-- ---------------------------------------------------------------------------
-- Admin-managed lists
-- ---------------------------------------------------------------------------
create table vibes (
  id            serial primary key,
  name          text not null unique,
  icon          text,
  venue_types   text[] not null,               -- e.g. {cafe}
  min_size      int not null check (min_size between 1 and 10),
  max_size      int not null check (max_size between 1 and 10),
  window_start  time not null default '00:00', -- allowed start times
  window_end    time not null default '23:59',
  active        boolean not null default true,
  check (min_size <= max_size)
);

create table interests (
  id        serial primary key,
  category  text not null,   -- hobbies, food, music, sports, movies, travel, books
  name      text not null,
  active    boolean not null default true,
  unique (category, name)
);

create table prompts (
  id      serial primary key,
  text    text not null unique,
  active  boolean not null default true
);

create table venues (
  id       serial primary key,
  name     text not null,
  type     text not null,                      -- cafe, beach, park, turf, restaurant, start_point, partner_venue
  area     text not null,
  geo      geography(point, 4326) not null,
  partner  boolean not null default false,
  active   boolean not null default true
);
create index venues_geo_idx on venues using gist (geo);

-- Exact meeting spots inside a venue ("lighthouse gate", "table by the window")
create table venue_spots (
  id          serial primary key,
  venue_id    int not null references venues(id) on delete cascade,
  name        text not null,
  photo_path  text,
  active      boolean not null default true
);

-- Partner-funded offers used for the shared coupon after a mutual Connect
create table venue_offers (
  id          serial primary key,
  venue_id    int not null references venues(id) on delete cascade,
  offer_text  text not null,
  valid_days  int not null default 30,
  active      boolean not null default true
);

create table preset_messages (
  code            text primary key,
  text            text not null,
  sender_role     sender_role_t not null default 'anyone',
  reply_codes     text[] not null default '{}',  -- presets allowed as replies to this one
  is_reply_only   boolean not null default false,
  needs_zone      boolean not null default false, -- sender must be inside the venue zone
  triggers_cancel boolean not null default false,
  active          boolean not null default true
);

-- ---------------------------------------------------------------------------
-- People
-- ---------------------------------------------------------------------------
-- Phone number lives only in auth.users (login OTP). Never copied here.
create table profiles (
  id             uuid primary key references auth.users(id) on delete cascade,
  first_name     text not null check (first_name ~ '^[A-Za-z][A-Za-z\- ]{1,29}$'),
  dob            date not null check (dob <= current_date - interval '18 years'),
  gender         gender_t not null,
  home_area      text,
  languages      text[] not null default '{}',
  intent         intent_t not null default 'not_sure',
  free_times     text[] not null default '{}',  -- weekday_morning, weekday_evening, weekend
  travel_km      int not null default 10 check (travel_km between 1 and 50),
  job_title      text check (length(job_title) <= 60),
  height_cm      int check (height_cm between 120 and 230),
  diet           text,
  drinks         text,
  smokes         text,
  religion       text,                          -- optional, shown only if set; never filterable in v1
  verified_at    timestamptz,                   -- set by KYC edge function (service role)
  strikes        int not null default 0,
  banned_until   timestamptz,
  host_score     numeric(2,1),
  created_at     timestamptz not null default now()
);

create table photos (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references profiles(id) on delete cascade,
  storage_path text not null,                   -- private bucket; signed URLs from an edge function
  position    int not null check (position between 1 and 6),
  selfie_matched boolean not null default false,
  unique (user_id, position)
);

create table user_vibes (
  user_id  uuid references profiles(id) on delete cascade,
  vibe_id  int references vibes(id) on delete cascade,
  primary key (user_id, vibe_id)
);

create table user_interests (
  user_id      uuid references profiles(id) on delete cascade,
  interest_id  int references interests(id) on delete cascade,
  primary key (user_id, interest_id)
);

create table profile_prompts (
  user_id    uuid references profiles(id) on delete cascade,
  prompt_id  int references prompts(id) on delete cascade,
  answer     text not null check (length(answer) between 1 and 150),
  primary key (user_id, prompt_id)
);

create table favourite_spots (
  user_id   uuid references profiles(id) on delete cascade,
  venue_id  int references venues(id) on delete cascade,
  notify    boolean not null default true,
  primary key (user_id, venue_id)
);

-- ---------------------------------------------------------------------------
-- Meetups and seats
-- ---------------------------------------------------------------------------
create table meetups (
  id               uuid primary key default gen_random_uuid(),
  host_id          uuid not null references profiles(id),
  vibe_id          int not null references vibes(id),
  venue_id         int not null references venues(id),
  spot_id          int references venue_spots(id),
  starts_at        timestamptz not null,
  size_per_gender  int not null check (size_per_gender between 1 and 10),
  note             text check (length(note) <= 140),
  approve_each     boolean not null default true,
  min_age          int not null default 18 check (min_age >= 18),
  max_age          int not null default 60,
  talk_minutes     int not null default 5,      -- 5 for 1+1; groups may use more
  status           meetup_status not null default 'open',
  cutoff_at        timestamptz not null,        -- ratio must be full by then
  talk_started_at  timestamptz,                 -- all present and "We've met" done
  created_at       timestamptz not null default now()
);
create index meetups_upcoming_idx on meetups (starts_at) where status in ('open', 'full');

create table seats (
  id               uuid primary key default gen_random_uuid(),
  meetup_id        uuid not null references meetups(id) on delete cascade,
  user_id          uuid not null references profiles(id),
  gender           gender_t not null,
  state            seat_state not null default 'requested',
  is_host          boolean not null default false,
  offer_expires_at timestamptz,                 -- waitlist offer window (15 min)
  created_at       timestamptz not null default now(),
  confirmed_at     timestamptz,
  unique (meetup_id, user_id)
);
create index seats_meetup_idx on seats (meetup_id, gender, state);

-- ---------------------------------------------------------------------------
-- At the venue
-- ---------------------------------------------------------------------------
create table arrivals (
  meetup_id   uuid references meetups(id) on delete cascade,
  user_id     uuid references profiles(id),
  arrived_at  timestamptz not null default now(),
  left_at     timestamptz,
  primary key (meetup_id, user_id)
);

-- Short-lived tokens for Bluetooth (rotating) and QR fallback
create table proximity_tokens (
  token       text primary key,
  meetup_id   uuid not null references meetups(id) on delete cascade,
  user_id     uuid not null references profiles(id),
  kind        text not null check (kind in ('ble', 'qr')),
  expires_at  timestamptz not null
);

create table met_taps (
  meetup_id  uuid references meetups(id) on delete cascade,
  user_id    uuid references profiles(id),
  tapped_at  timestamptz not null default now(),
  primary key (meetup_id, user_id)
);

create table met_pairs (
  meetup_id  uuid references meetups(id) on delete cascade,
  user_a     uuid references profiles(id),
  user_b     uuid references profiles(id),
  method     text not null check (method in ('ble', 'qr')),
  at         timestamptz not null default now(),
  primary key (meetup_id, user_a, user_b),
  check (user_a < user_b)
);

-- Check-in = tapped "We've met" AND proven close to another member
create table checkins (
  meetup_id     uuid references meetups(id) on delete cascade,
  user_id       uuid references profiles(id),
  checked_in_at timestamptz not null default now(),
  primary key (meetup_id, user_id)
);

create table decisions (
  meetup_id   uuid references meetups(id) on delete cascade,
  from_user   uuid references profiles(id),
  to_user     uuid references profiles(id),
  choice      decision_t not null,
  updated_at  timestamptz not null default now(),
  primary key (meetup_id, from_user, to_user)
);

create table matches (
  id          uuid primary key default gen_random_uuid(),
  meetup_id   uuid not null references meetups(id),
  user_a      uuid not null references profiles(id),
  user_b      uuid not null references profiles(id),
  created_at  timestamptz not null default now(),
  unique (meetup_id, user_a, user_b),
  check (user_a < user_b)
);

create table coupons (
  id           uuid primary key default gen_random_uuid(),
  match_id     uuid not null unique references matches(id) on delete cascade,
  venue_id     int not null references venues(id),
  offer_text   text not null,
  code         text not null unique,
  expires_at   timestamptz not null,
  redeemed_at  timestamptz
);

create table messages (
  id          uuid primary key default gen_random_uuid(),
  match_id    uuid not null references matches(id) on delete cascade,
  sender_id   uuid not null references profiles(id),
  body        text not null check (length(body) between 1 and 1000),
  created_at  timestamptz not null default now()
);

create table meetup_updates (
  id           uuid primary key default gen_random_uuid(),
  meetup_id    uuid not null references meetups(id) on delete cascade,
  sender_id    uuid not null references profiles(id),
  preset_code  text not null references preset_messages(code),
  reply_to     uuid references meetup_updates(id),
  created_at   timestamptz not null default now()
);

create table ratings (
  meetup_id   uuid references meetups(id) on delete cascade,
  user_id     uuid references profiles(id),
  stars       int not null check (stars between 1 and 5),
  created_at  timestamptz not null default now(),
  primary key (meetup_id, user_id)
);

create table reports (
  id           uuid primary key default gen_random_uuid(),
  reporter_id  uuid not null references profiles(id),
  reported_id  uuid not null references profiles(id),
  meetup_id    uuid references meetups(id),
  reason       text not null,
  details      text check (length(details) <= 500),
  urgent       boolean not null default false,
  status       text not null default 'open',
  created_at   timestamptz not null default now()
);

-- ---------------------------------------------------------------------------
-- Triggers: contact-info filter, gender lock
-- ---------------------------------------------------------------------------
create or replace function trg_block_contact_info() returns trigger
language plpgsql as $$
begin
  if tg_table_name = 'profiles' then
    if contains_contact_info(new.first_name) or contains_contact_info(new.job_title) then
      raise exception 'Contact details are not allowed in your profile' using errcode = 'P0001';
    end if;
  elsif tg_table_name = 'profile_prompts' then
    if contains_contact_info(new.answer) then
      raise exception 'Contact details are not allowed in prompts' using errcode = 'P0001';
    end if;
  elsif tg_table_name = 'meetups' then
    if contains_contact_info(new.note) then
      raise exception 'Contact details are not allowed in meetup notes' using errcode = 'P0001';
    end if;
  end if;
  return new;
end $$;

create trigger profiles_contact before insert or update on profiles
  for each row execute function trg_block_contact_info();
create trigger prompts_contact before insert or update on profile_prompts
  for each row execute function trg_block_contact_info();
create trigger meetups_contact before insert or update on meetups
  for each row execute function trg_block_contact_info();

-- Gender and date of birth cannot change after verification (support only, via service role).
create or replace function trg_lock_identity() returns trigger
language plpgsql as $$
begin
  if old.verified_at is not null
     and (new.gender <> old.gender or new.dob <> old.dob)
     and coalesce(auth.role(), '') <> 'service_role' then
    raise exception 'Gender and date of birth are locked after verification' using errcode = 'P0001';
  end if;
  if new.verified_at is distinct from old.verified_at and coalesce(auth.role(), '') <> 'service_role' then
    raise exception 'Verification is set by the system only' using errcode = 'P0001';
  end if;
  if (new.strikes <> old.strikes or new.banned_until is distinct from old.banned_until
      or new.host_score is distinct from old.host_score)
     and coalesce(auth.role(), '') <> 'service_role' and current_user <> 'postgres' then
    raise exception 'Not allowed' using errcode = 'P0001';
  end if;
  return new;
end $$;

create trigger profiles_lock before update on profiles
  for each row execute function trg_lock_identity();

-- ---------------------------------------------------------------------------
-- Internal: who is "me", and guards
-- ---------------------------------------------------------------------------
create or replace function me_profile() returns profiles
language plpgsql stable security definer set search_path = public, extensions as $$
declare p profiles;
begin
  select * into p from profiles where id = auth.uid();
  if p.id is null then raise exception 'Create your profile first' using errcode = 'P0001'; end if;
  return p;
end $$;

create or replace function assert_can_meet(p profiles) returns void
language plpgsql stable as $$
begin
  if p.verified_at is null then
    raise exception 'Verify your selfie and ID first' using errcode = 'P0001';
  end if;
  if p.banned_until is not null and p.banned_until > now() then
    raise exception 'Your account is paused until %', to_char(p.banned_until, 'DD Mon') using errcode = 'P0001';
  end if;
end $$;

-- Strikes: 3 in 60 days = 30-day pause from joining
create or replace function add_strike(p_user uuid, p_count int) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  update profiles set strikes = strikes + p_count where id = p_user;
  update profiles set banned_until = now() + interval '30 days'
   where id = p_user and strikes >= 3 and (banned_until is null or banned_until < now());
end $$;

-- ---------------------------------------------------------------------------
-- Meetup creation
-- ---------------------------------------------------------------------------
create or replace function create_meetup(
  p_vibe_id int, p_venue_id int, p_spot_id int, p_starts_at timestamptz,
  p_size int, p_note text default null, p_approve_each boolean default true,
  p_min_age int default 18, p_max_age int default 60
) returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare
  p profiles := me_profile();
  v vibes; ve venues; new_id uuid; hosting int; local_t time;
begin
  perform assert_can_meet(p);

  select * into v from vibes where id = p_vibe_id and active;
  if v.id is null then raise exception 'Pick a vibe from the list' using errcode = 'P0001'; end if;

  select * into ve from venues where id = p_venue_id and active;
  if ve.id is null then raise exception 'Pick an approved venue' using errcode = 'P0001'; end if;
  if not (ve.type = any (v.venue_types)) then
    raise exception 'This venue does not fit the vibe' using errcode = 'P0001';
  end if;
  if p_spot_id is not null and not exists (select 1 from venue_spots where id = p_spot_id and venue_id = p_venue_id and active) then
    raise exception 'Pick a meeting spot at this venue' using errcode = 'P0001';
  end if;

  if p_size < v.min_size or p_size > v.max_size then
    raise exception 'Group size for % is %+% to %+%', v.name, v.min_size, v.min_size, v.max_size, v.max_size using errcode = 'P0001';
  end if;
  if p_starts_at < now() + interval '4 hours' or p_starts_at > now() + interval '14 days' then
    raise exception 'Start time must be 4 hours to 14 days from now' using errcode = 'P0001';
  end if;
  local_t := (p_starts_at at time zone 'Asia/Kolkata')::time;
  if local_t < v.window_start or local_t > v.window_end then
    raise exception '% runs between % and %', v.name, to_char(v.window_start, 'HH24:MI'), to_char(v.window_end, 'HH24:MI') using errcode = 'P0001';
  end if;
  if age_years(p.dob) < p_min_age or age_years(p.dob) > p_max_age then
    raise exception 'Your own age must fit the age range' using errcode = 'P0001';
  end if;

  select count(*) into hosting from meetups
   where host_id = p.id and status in ('open', 'full') and starts_at > now();
  if hosting >= 2 then raise exception 'You can host up to 2 upcoming meetups' using errcode = 'P0001'; end if;

  insert into meetups (host_id, vibe_id, venue_id, spot_id, starts_at, size_per_gender, note,
                       approve_each, min_age, max_age, talk_minutes, cutoff_at)
  values (p.id, v.id, ve.id, p_spot_id, p_starts_at, p_size, p_note, p_approve_each,
          p_min_age, p_max_age, case when p_size = 1 then 5 else 15 end,
          p_starts_at - interval '3 hours')
  returning id into new_id;

  -- Host takes one seat of their own gender
  insert into seats (meetup_id, user_id, gender, state, is_host, confirmed_at)
  values (new_id, p.id, p.gender, 'confirmed', true, now());

  perform refresh_meetup_status(new_id);
  return new_id;
end $$;

-- open / full based on confirmed seats
create or replace function refresh_meetup_status(p_meetup uuid) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare m meetups; men int; women int;
begin
  select * into m from meetups where id = p_meetup;
  if m.status in ('cancelled', 'done') then return; end if;
  select count(*) filter (where gender = 'man'), count(*) filter (where gender = 'woman')
    into men, women from seats where meetup_id = p_meetup and state = 'confirmed';
  update meetups set status = case when men >= m.size_per_gender and women >= m.size_per_gender then 'full' else 'open' end::meetup_status
   where id = p_meetup;
end $$;

-- ---------------------------------------------------------------------------
-- Seats: request -> (host approves) -> deposit paid -> confirm_seat
-- ---------------------------------------------------------------------------
create or replace function request_seat(p_meetup uuid) returns seat_state
language plpgsql security definer set search_path = public, extensions as $$
declare
  p profiles := me_profile(); m meetups; active_seats int; result seat_state; taken int;
begin
  perform assert_can_meet(p);
  select * into m from meetups where id = p_meetup for update;
  if m.id is null or m.status not in ('open', 'full') or m.starts_at < now() then
    raise exception 'This meetup is not open' using errcode = 'P0001';
  end if;
  if age_years(p.dob) not between m.min_age and m.max_age then
    raise exception 'This meetup is for ages % to %', m.min_age, m.max_age using errcode = 'P0001';
  end if;
  if exists (select 1 from seats where meetup_id = p_meetup and user_id = p.id) then
    raise exception 'You already have a request for this meetup' using errcode = 'P0001';
  end if;
  select count(*) into active_seats from seats s join meetups mm on mm.id = s.meetup_id
   where s.user_id = p.id and not s.is_host and s.state in ('requested', 'approved', 'confirmed')
     and mm.starts_at > now() and mm.status in ('open', 'full');
  if active_seats >= 3 then raise exception 'You can hold up to 3 upcoming seats' using errcode = 'P0001'; end if;

  select count(*) into taken from seats
   where meetup_id = p_meetup and gender = p.gender and state = 'confirmed';
  if taken >= m.size_per_gender then
    result := 'waitlisted';
  elsif m.approve_each then
    result := 'requested';
  else
    result := 'approved';   -- auto-accept: next step is the deposit
  end if;

  insert into seats (meetup_id, user_id, gender, state, offer_expires_at)
  values (p_meetup, p.id, p.gender, result,
          case when result = 'approved' then now() + interval '15 minutes' end);
  return result;
end $$;

create or replace function host_decide_seat(p_seat uuid, p_approve boolean) returns seat_state
language plpgsql security definer set search_path = public, extensions as $$
declare s seats; m meetups;
begin
  select * into s from seats where id = p_seat for update;
  select * into m from meetups where id = s.meetup_id;
  if m.host_id is distinct from auth.uid() then raise exception 'Only the host can do this' using errcode = 'P0001'; end if;
  if s.state <> 'requested' then raise exception 'This request was already handled' using errcode = 'P0001'; end if;
  update seats set state = case when p_approve then 'approved' else 'declined' end::seat_state,
                   offer_expires_at = case when p_approve then now() + interval '15 minutes' end
   where id = p_seat returning state into s.state;
  return s.state;
end $$;

-- Called ONLY by the payments webhook (service role) after the deposit is paid.
-- Locks the meetup row so two people can never take the same last seat.
create or replace function confirm_seat(p_seat uuid) returns seat_state
language plpgsql security definer set search_path = public, extensions as $$
declare s seats; m meetups; taken int; result seat_state;
begin
  select * into s from seats where id = p_seat for update;
  if s.id is null then raise exception 'Seat not found' using errcode = 'P0001'; end if;
  select * into m from meetups where id = s.meetup_id for update;
  if s.state <> 'approved' then raise exception 'Seat is not waiting for a deposit' using errcode = 'P0001'; end if;
  if m.status not in ('open', 'full') then raise exception 'This meetup is not open' using errcode = 'P0001'; end if;

  select count(*) into taken from seats
   where meetup_id = m.id and gender = s.gender and state = 'confirmed';

  if taken >= m.size_per_gender then
    result := 'waitlisted';     -- payments webhook refunds the deposit
  else
    result := 'confirmed';
  end if;
  update seats set state = result, confirmed_at = case when result = 'confirmed' then now() end,
                   offer_expires_at = null
   where id = p_seat;
  perform refresh_meetup_status(m.id);
  return result;
end $$;

-- Move the first waitlisted person of that gender up; they get 15 minutes to pay.
create or replace function promote_waitlist(p_meetup uuid, p_gender gender_t) returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare next_seat uuid;
begin
  select id into next_seat from seats
   where meetup_id = p_meetup and gender = p_gender and state = 'waitlisted'
   order by created_at limit 1 for update skip locked;
  if next_seat is not null then
    update seats set state = 'approved', offer_expires_at = now() + interval '15 minutes' where id = next_seat;
  end if;
  return next_seat;
end $$;

create or replace function cancel_my_seat(p_meetup uuid) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare s seats; m meetups; hrs numeric; outcome text := 'refund';
begin
  select * into s from seats where meetup_id = p_meetup and user_id = auth.uid() for update;
  if s.id is null or s.state in ('cancelled', 'declined', 'no_show') then
    raise exception 'No active seat to cancel' using errcode = 'P0001';
  end if;
  if s.is_host then raise exception 'Hosts cancel the whole meetup instead' using errcode = 'P0001'; end if;
  select * into m from meetups where id = p_meetup for update;
  hrs := extract(epoch from (m.starts_at - now())) / 3600;

  update seats set state = 'cancelled' where id = s.id;
  if s.state = 'confirmed' then
    if hrs < 12 then
      perform add_strike(s.user_id, 1);
      outcome := 'deposit_kept';
    end if;
    perform promote_waitlist(p_meetup, s.gender);
    perform refresh_meetup_status(p_meetup);
  end if;
  return outcome;
end $$;

create or replace function cancel_meetup(p_meetup uuid) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare m meetups;
begin
  select * into m from meetups where id = p_meetup for update;
  if m.host_id is distinct from auth.uid() then raise exception 'Only the host can do this' using errcode = 'P0001'; end if;
  if m.status in ('cancelled', 'done') then return; end if;
  update meetups set status = 'cancelled' where id = p_meetup;
  update seats set state = 'cancelled' where meetup_id = p_meetup and state in ('requested', 'approved', 'confirmed', 'waitlisted');
  if m.starts_at - now() < interval '12 hours' then perform add_strike(m.host_id, 1); end if;
end $$;

-- Cut-off (3 hours before start): if the ratio is not full, the host chooses shrink or cancel.
-- Shrink keeps the earliest confirmed seats per gender and sends later ones to the waitlist.
create or replace function shrink_meetup(p_meetup uuid, p_new_size int) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare m meetups;
begin
  select * into m from meetups where id = p_meetup for update;
  if m.host_id is distinct from auth.uid() then raise exception 'Only the host can do this' using errcode = 'P0001'; end if;
  if p_new_size < 1 or p_new_size >= m.size_per_gender then raise exception 'Pick a smaller size' using errcode = 'P0001'; end if;
  update meetups set size_per_gender = p_new_size,
                     talk_minutes = case when p_new_size = 1 then 5 else talk_minutes end
   where id = p_meetup;
  with ranked as (
    select id, row_number() over (partition by gender order by is_host desc, confirmed_at) rn
      from seats where meetup_id = p_meetup and state = 'confirmed'
  )
  update seats set state = 'waitlisted', confirmed_at = null
   where id in (select id from ranked where rn > p_new_size);
  perform refresh_meetup_status(p_meetup);
end $$;

-- ---------------------------------------------------------------------------
-- Discovery (masked names only)
-- ---------------------------------------------------------------------------
create or replace function feed_meetups(
  p_lat double precision, p_lng double precision, p_radius_km int default 10,
  p_vibe_id int default null, p_seats_for_me boolean default false, p_limit int default 50
) returns table (
  meetup_id uuid, vibe text, venue_name text, venue_area text, starts_at timestamptz,
  size_per_gender int, men_confirmed int, women_confirmed int,
  host_name text, host_age int, host_verified boolean, host_score numeric,
  distance_m int, seat_open_for_me boolean, my_seat seat_state
)
language sql stable security definer set search_path = public, extensions as $$
  with me as (select * from profiles where id = auth.uid()),
  pt as (select st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography g),
  base as (
    select m.*, v.name vibe_name, ve.name ve_name, ve.area ve_area, ve.id ve_id,
           st_distance(ve.geo, (select g from pt))::int dist,
           (select count(*) from seats s where s.meetup_id = m.id and s.state = 'confirmed' and s.gender = 'man')::int men,
           (select count(*) from seats s where s.meetup_id = m.id and s.state = 'confirmed' and s.gender = 'woman')::int women,
           h.first_name h_name, h.dob h_dob, h.verified_at h_ver, h.host_score h_score
      from meetups m
      join vibes v on v.id = m.vibe_id
      join venues ve on ve.id = m.venue_id
      join profiles h on h.id = m.host_id
     where m.status in ('open', 'full') and m.starts_at > now()
       and st_dwithin(ve.geo, (select g from pt), p_radius_km * 1000)
       and (p_vibe_id is null or m.vibe_id = p_vibe_id)
  )
  select b.id, b.vibe_name, b.ve_name, b.ve_area, b.starts_at, b.size_per_gender, b.men, b.women,
         mask_name(b.h_name), age_years(b.h_dob), b.h_ver is not null, b.h_score, b.dist,
         case (select gender from me) when 'man' then b.men < b.size_per_gender else b.women < b.size_per_gender end,
         (select state from seats s where s.meetup_id = b.id and s.user_id = auth.uid())
    from base b
   where not p_seats_for_me
      or case (select gender from me) when 'man' then b.men < b.size_per_gender else b.women < b.size_per_gender end
   order by
     -- shared vibes and favourite spots first, then seats needed, then distance and time
     (exists (select 1 from user_vibes uv where uv.user_id = auth.uid() and uv.vibe_id = b.vibe_id))::int
       + (exists (select 1 from favourite_spots f where f.user_id = auth.uid() and f.venue_id = b.ve_id))::int desc,
     b.dist / 1000 asc,
     b.starts_at asc
   limit p_limit
$$;

-- Map: one pin per venue inside the visible area
create or replace function map_venues(
  p_min_lng double precision, p_min_lat double precision,
  p_max_lng double precision, p_max_lat double precision,
  p_vibe_id int default null, p_only_my_spots boolean default false
) returns table (venue_id int, name text, type text, lng double precision, lat double precision,
                 open_meetups int, vibe_ids int[], is_my_spot boolean)
language sql stable security definer set search_path = public, extensions as $$
  select ve.id, ve.name, ve.type, st_x(ve.geo::geometry), st_y(ve.geo::geometry),
         count(m.id)::int,
         coalesce(array_agg(distinct m.vibe_id) filter (where m.id is not null), '{}'),
         exists (select 1 from favourite_spots f where f.user_id = auth.uid() and f.venue_id = ve.id)
    from venues ve
    left join meetups m on m.venue_id = ve.id and m.status in ('open', 'full') and m.starts_at > now()
         and (p_vibe_id is null or m.vibe_id = p_vibe_id)
   where ve.active
     and ve.geo::geometry && st_makeenvelope(p_min_lng, p_min_lat, p_max_lng, p_max_lat, 4326)
     and (not p_only_my_spots or exists (select 1 from favourite_spots f where f.user_id = auth.uid() and f.venue_id = ve.id))
   group by ve.id
  having count(m.id) > 0 or p_only_my_spots
$$;

-- Others' profile before meeting: masked name, age, vibes. No photos.
create or replace function public_profile(p_user uuid)
returns table (user_id uuid, name text, age int, gender gender_t, verified boolean, host_score numeric, vibes text[])
language sql stable security definer set search_path = public, extensions as $$
  select p.id, mask_name(p.first_name), age_years(p.dob), p.gender, p.verified_at is not null, p.host_score,
         array(select v.name from user_vibes uv join vibes v on v.id = uv.vibe_id where uv.user_id = p.id order by v.name limit 5)
    from profiles p where p.id = p_user
$$;

-- ---------------------------------------------------------------------------
-- Preset updates (no typing before meeting)
-- ---------------------------------------------------------------------------
create or replace function send_update(p_meetup uuid, p_code text, p_reply_to uuid default null) returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare
  pm preset_messages; m meetups; s seats; parent meetup_updates; parent_pm preset_messages; new_id uuid;
begin
  select * into pm from preset_messages where code = p_code and active;
  if pm.code is null then raise exception 'Unknown message' using errcode = 'P0001'; end if;
  select * into m from meetups where id = p_meetup;
  select * into s from seats where meetup_id = p_meetup and user_id = auth.uid() and state = 'confirmed';
  if s.id is null then raise exception 'Only confirmed members can send updates' using errcode = 'P0001'; end if;
  if m.status not in ('open', 'full') or now() > m.starts_at + interval '30 minutes' then
    raise exception 'Updates are closed for this meetup' using errcode = 'P0001';
  end if;
  if exists (select 1 from checkins where meetup_id = p_meetup and user_id = auth.uid()) then
    raise exception 'You have already met' using errcode = 'P0001';
  end if;
  if pm.sender_role = 'host' and not s.is_host then raise exception 'Only the host can send this' using errcode = 'P0001'; end if;
  if pm.needs_zone and not exists (select 1 from arrivals where meetup_id = p_meetup and user_id = auth.uid()) then
    raise exception 'You need to be at the venue to send this' using errcode = 'P0001';
  end if;

  if p_reply_to is not null then
    select * into parent from meetup_updates where id = p_reply_to and meetup_id = p_meetup;
    select * into parent_pm from preset_messages where code = parent.preset_code;
    if parent.id is null or not (p_code = any (parent_pm.reply_codes)) then
      raise exception 'That reply does not fit this message' using errcode = 'P0001';
    end if;
  elsif pm.is_reply_only then
    raise exception 'This can only be sent as a reply' using errcode = 'P0001';
  end if;

  if exists (select 1 from meetup_updates where meetup_id = p_meetup and sender_id = auth.uid()
               and preset_code = p_code and created_at > now() - interval '10 minutes') then
    raise exception 'You sent this a moment ago' using errcode = 'P0001';
  end if;

  insert into meetup_updates (meetup_id, sender_id, preset_code, reply_to)
  values (p_meetup, auth.uid(), p_code, p_reply_to) returning id into new_id;

  if pm.triggers_cancel then
    if s.is_host then perform cancel_meetup(p_meetup); else perform cancel_my_seat(p_meetup); end if;
  end if;
  return new_id;
end $$;

create or replace function meetup_updates_feed(p_meetup uuid)
returns table (id uuid, sender_name text, is_host boolean, text text, reply_to uuid, reply_codes text[], created_at timestamptz)
language sql stable security definer set search_path = public, extensions as $$
  select u.id, mask_name(p.first_name), s.is_host, pm.text, u.reply_to, pm.reply_codes, u.created_at
    from meetup_updates u
    join profiles p on p.id = u.sender_id
    join preset_messages pm on pm.code = u.preset_code
    join seats s on s.meetup_id = u.meetup_id and s.user_id = u.sender_id
   where u.meetup_id = p_meetup
     and exists (select 1 from seats me where me.meetup_id = p_meetup and me.user_id = auth.uid() and me.state = 'confirmed')
   order by u.created_at
$$;

-- ---------------------------------------------------------------------------
-- At the venue: arrival -> Tap & Talk -> We've met -> talk timer -> decisions
-- ---------------------------------------------------------------------------
create or replace function record_arrival(p_meetup uuid, p_lat double precision, p_lng double precision) returns boolean
language plpgsql security definer set search_path = public, extensions as $$
declare m meetups; ve venues;
begin
  select * into m from meetups where id = p_meetup;
  select * into ve from venues where id = m.venue_id;
  if not exists (select 1 from seats where meetup_id = p_meetup and user_id = auth.uid() and state = 'confirmed') then
    raise exception 'No confirmed seat' using errcode = 'P0001';
  end if;
  if now() < m.starts_at - interval '30 minutes' or now() > m.starts_at + interval '30 minutes' then
    raise exception 'Arrival opens 30 minutes before the start' using errcode = 'P0001';
  end if;
  if not st_dwithin(ve.geo, st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography, 150) then
    return false;
  end if;
  insert into arrivals (meetup_id, user_id) values (p_meetup, auth.uid())
  on conflict (meetup_id, user_id) do update set left_at = null;
  return true;
end $$;

-- Side-effect free: is this point inside the venue zone? Used to detect leaving after the meetup.
create or replace function inside_venue(p_meetup uuid, p_lat double precision, p_lng double precision) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select st_dwithin(ve.geo, st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography, 150)
    from meetups m join venues ve on ve.id = m.venue_id
   where m.id = p_meetup
     and exists (select 1 from seats s where s.meetup_id = m.id and s.user_id = auth.uid() and s.state in ('confirmed', 'no_show'))
$$;

-- Tap & Talk screen: everyone who has arrived, masked names, photo paths (signed by edge function).
create or replace function arrived_members(p_meetup uuid)
returns table (user_id uuid, name text, age int, gender gender_t, photo_path text, arrived_at timestamptz, met boolean, ble_token text)
language plpgsql stable security definer set search_path = public, extensions as $$
begin
  if not exists (select 1 from arrivals a0 where a0.meetup_id = p_meetup and a0.user_id = auth.uid()) then
    raise exception 'Photos show once you reach the venue' using errcode = 'P0001';
  end if;
  return query
    select p.id, mask_name(p.first_name), age_years(p.dob), p.gender,
           (select ph.storage_path from photos ph where ph.user_id = p.id order by ph.position limit 1),
           a.arrived_at,
           exists (select 1 from checkins c where c.meetup_id = p_meetup and c.user_id = p.id),
           -- latest Bluetooth token of that member, so this phone knows which signal to look for
           (select t.token from proximity_tokens t where t.meetup_id = p_meetup and t.user_id = p.id
               and t.kind = 'ble' and t.expires_at > now() order by t.expires_at desc limit 1)
      from arrivals a join profiles p on p.id = a.user_id
     where a.meetup_id = p_meetup and a.user_id <> auth.uid()
     order by a.arrived_at;
end $$;

-- Used by the voice edge function before it issues a LiveKit/Agora token.
create or replace function can_tap_talk(p_meetup uuid) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select exists (select 1 from arrivals a where a.meetup_id = p_meetup and a.user_id = auth.uid() and a.left_at is null)
     and not exists (select 1 from checkins c where c.meetup_id = p_meetup and c.user_id = auth.uid())
     and exists (select 1 from meetups m where m.id = p_meetup and now() <= m.starts_at + interval '30 minutes')
$$;

-- Token the phone broadcasts over Bluetooth (kind 'ble', 10 min) or shows as QR (kind 'qr', 2 min).
create or replace function issue_proximity_token(p_meetup uuid, p_kind text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare t text;
begin
  if not exists (select 1 from arrivals where meetup_id = p_meetup and user_id = auth.uid()) then
    raise exception 'You need to be at the venue' using errcode = 'P0001';
  end if;
  -- BLE tokens are UUIDs so the phone can advertise them as a Bluetooth service UUID
  -- (the only custom data iPhone allows in an advertisement).
  t := case p_kind when 'ble' then gen_random_uuid()::text else encode(gen_random_bytes(12), 'hex') end;
  insert into proximity_tokens (token, meetup_id, user_id, kind, expires_at)
  values (t, p_meetup, auth.uid(), p_kind,
          now() + case p_kind when 'qr' then interval '2 minutes' else interval '10 minutes' end);
  delete from proximity_tokens where expires_at < now() - interval '1 hour';
  return t;
end $$;

-- "We've met". Pass the other phone's token seen over Bluetooth or scanned from QR.
-- A person is checked in when they tapped AND a proven pair links them to someone who also tapped.
create or replace function tap_met(p_meetup uuid, p_other_token text default null) returns boolean
language plpgsql security definer set search_path = public, extensions as $$
declare tk proximity_tokens; me uuid := auth.uid(); m meetups; confirmed_cnt int; checked_cnt int;
begin
  if not exists (select 1 from arrivals where meetup_id = p_meetup and user_id = me) then
    raise exception 'You need to be at the venue' using errcode = 'P0001';
  end if;
  insert into met_taps (meetup_id, user_id) values (p_meetup, me) on conflict do nothing;

  if p_other_token is not null then
    select * into tk from proximity_tokens
     where token = p_other_token and meetup_id = p_meetup and expires_at > now() and user_id <> me;
    if tk.token is null then raise exception 'Could not confirm. Try the QR code' using errcode = 'P0001'; end if;
    insert into met_pairs (meetup_id, user_a, user_b, method)
    values (p_meetup, least(me, tk.user_id), greatest(me, tk.user_id), tk.kind)
    on conflict do nothing;
  end if;

  -- Check in everyone who tapped and has a pair with someone who also tapped
  insert into checkins (meetup_id, user_id)
  select p_meetup, t.user_id from met_taps t
   where t.meetup_id = p_meetup
     and exists (select 1 from met_pairs mp join met_taps t2 on t2.meetup_id = mp.meetup_id
                  and t2.user_id = case when mp.user_a = t.user_id then mp.user_b else mp.user_a end
                 where mp.meetup_id = p_meetup and t.user_id in (mp.user_a, mp.user_b))
  on conflict do nothing;

  -- Start the talk timer when every confirmed member is checked in
  select * into m from meetups where id = p_meetup for update;
  select count(*) into confirmed_cnt from seats where meetup_id = p_meetup and state = 'confirmed';
  select count(*) into checked_cnt from checkins where meetup_id = p_meetup;
  if m.talk_started_at is null and checked_cnt >= confirmed_cnt then
    update meetups set talk_started_at = now() where id = p_meetup;
  end if;

  return exists (select 1 from checkins where meetup_id = p_meetup and user_id = me);
end $$;

-- Run by cron 30 minutes after start: absent members get no-show strikes;
-- if at least one man and one woman checked in, their timer starts.
create or replace function close_arrivals(p_meetup uuid) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare m meetups; r record;
begin
  select * into m from meetups where id = p_meetup for update;
  if m.status in ('cancelled', 'done') or now() < m.starts_at + interval '30 minutes' then return; end if;
  for r in select s.* from seats s where s.meetup_id = p_meetup and s.state = 'confirmed'
             and not exists (select 1 from checkins c where c.meetup_id = p_meetup and c.user_id = s.user_id) loop
    update seats set state = 'no_show' where id = r.id;
    perform add_strike(r.user_id, 2);
  end loop;
  if m.talk_started_at is null
     and exists (select 1 from checkins c join seats s on s.meetup_id = c.meetup_id and s.user_id = c.user_id where c.meetup_id = p_meetup and s.gender = 'man')
     and exists (select 1 from checkins c join seats s on s.meetup_id = c.meetup_id and s.user_id = c.user_id where c.meetup_id = p_meetup and s.gender = 'woman') then
    update meetups set talk_started_at = now() where id = p_meetup;
  end if;
  update meetups set status = 'done' where id = p_meetup;
end $$;

create or replace function talk_timer(p_meetup uuid)
returns table (talk_started_at timestamptz, decisions_open_at timestamptz, seconds_left int)
language sql stable security definer set search_path = public, extensions as $$
  select m.talk_started_at,
         m.talk_started_at + make_interval(mins => m.talk_minutes),
         greatest(0, extract(epoch from (m.talk_started_at + make_interval(mins => m.talk_minutes) - now())))::int
    from meetups m
   where m.id = p_meetup
     and exists (select 1 from checkins c where c.meetup_id = p_meetup and c.user_id = auth.uid())
$$;

-- Results for a user are released when they leave the venue zone, or 1 hour after decisions open.
create or replace function is_released(p_meetup uuid, p_user uuid) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select exists (select 1 from arrivals a where a.meetup_id = p_meetup and a.user_id = p_user and a.left_at is not null)
      or exists (select 1 from meetups m where m.id = p_meetup and m.talk_started_at is not null
                   and now() >= m.talk_started_at + make_interval(mins => m.talk_minutes) + interval '1 hour')
$$;

create or replace function set_decision(p_meetup uuid, p_to_user uuid, p_choice decision_t) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare m meetups; my_g gender_t; their_g gender_t;
begin
  select * into m from meetups where id = p_meetup;
  if m.talk_started_at is null or now() < m.talk_started_at + make_interval(mins => m.talk_minutes) then
    raise exception 'Connect or Pass opens after the talk timer' using errcode = 'P0001';
  end if;
  if not exists (select 1 from checkins where meetup_id = p_meetup and user_id = auth.uid())
     or not exists (select 1 from checkins where meetup_id = p_meetup and user_id = p_to_user) then
    raise exception 'Only people who met can connect' using errcode = 'P0001';
  end if;
  select gender into my_g from seats where meetup_id = p_meetup and user_id = auth.uid();
  select gender into their_g from seats where meetup_id = p_meetup and user_id = p_to_user;
  if my_g = their_g then raise exception 'Connect is with the other gender only' using errcode = 'P0001'; end if;
  if is_released(p_meetup, auth.uid()) then
    raise exception 'Results are out; choices are final' using errcode = 'P0001';
  end if;
  insert into decisions (meetup_id, from_user, to_user, choice) values (p_meetup, auth.uid(), p_to_user, p_choice)
  on conflict (meetup_id, from_user, to_user) do update set choice = excluded.choice, updated_at = now();
end $$;

create or replace function record_leave(p_meetup uuid) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  update arrivals set left_at = coalesce(left_at, now()) where meetup_id = p_meetup and user_id = auth.uid();
  perform process_results(p_meetup);
end $$;

-- Creates matches (and the shared coupon) for mutual Connects once BOTH people are released.
create or replace function process_results(p_meetup uuid) returns int
language plpgsql security definer set search_path = public, extensions as $$
declare r record; mid uuid; off venue_offers; m meetups; made int := 0;
begin
  select * into m from meetups where id = p_meetup;
  for r in
    select least(d1.from_user, d1.to_user) a, greatest(d1.from_user, d1.to_user) b
      from decisions d1
      join decisions d2 on d2.meetup_id = d1.meetup_id and d2.from_user = d1.to_user and d2.to_user = d1.from_user
     where d1.meetup_id = p_meetup and d1.choice = 'connect' and d2.choice = 'connect'
       and d1.from_user < d1.to_user
  loop
    if is_released(p_meetup, r.a) and is_released(p_meetup, r.b) then
      insert into matches (meetup_id, user_a, user_b) values (p_meetup, r.a, r.b)
      on conflict do nothing returning id into mid;
      if mid is not null then
        made := made + 1;
        select * into off from venue_offers where venue_id = m.venue_id and active order by id limit 1;
        if off.id is not null then
          insert into coupons (match_id, venue_id, offer_text, code, expires_at)
          values (mid, m.venue_id, off.offer_text,
                  'COOP-' || upper(substr(encode(gen_random_bytes(4), 'hex'), 1, 6)),
                  now() + make_interval(days => off.valid_days));
        end if;
      end if;
    end if;
  end loop;
  return made;
end $$;

-- What the results screen shows: 'pending', 'match' (full first name revealed) or 'no_match'.
create or replace function my_results(p_meetup uuid)
returns table (status text, match_id uuid, other_user uuid, other_first_name text, coupon_code text, coupon_offer text)
language plpgsql security definer set search_path = public, extensions as $$
declare me uuid := auth.uid(); pending_others int;
begin
  perform process_results(p_meetup);
  if not is_released(p_meetup, me) then
    return query select 'pending'::text, null::uuid, null::uuid, null::text, null::text, null::text;
    return;
  end if;
  if exists (select 1 from matches where meetup_id = p_meetup and me in (user_a, user_b)) then
    return query
      select 'match'::text, mt.id, o.id, o.first_name, c.code, c.offer_text
        from matches mt
        join profiles o on o.id = case when mt.user_a = me then mt.user_b else mt.user_a end
        left join coupons c on c.match_id = mt.id
       where mt.meetup_id = p_meetup and me in (mt.user_a, mt.user_b);
    return;
  end if;
  -- someone I connected with, who connected back, is not released yet -> still pending
  select count(*) into pending_others from decisions d1
    join decisions d2 on d2.meetup_id = d1.meetup_id and d2.from_user = d1.to_user and d2.to_user = d1.from_user
   where d1.meetup_id = p_meetup and d1.from_user = me and d1.choice = 'connect' and d2.choice = 'connect'
     and not is_released(p_meetup, d1.to_user);
  if pending_others > 0 then
    return query select 'pending'::text, null::uuid, null::uuid, null::text, null::text, null::text;
  else
    return query select 'no_match'::text, null::uuid, null::uuid, null::text, null::text, null::text;
  end if;
end $$;

-- Full profile only between matched people
create or replace function match_profile(p_other uuid)
returns table (user_id uuid, first_name text, age int, home_area text, intent intent_t, job_title text, photos text[])
language sql stable security definer set search_path = public, extensions as $$
  select p.id, p.first_name, age_years(p.dob), p.home_area, p.intent, p.job_title,
         array(select storage_path from photos where user_id = p.id order by position)
    from profiles p
   where p.id = p_other
     and exists (select 1 from matches m where (m.user_a = auth.uid() and m.user_b = p_other)
                                           or (m.user_b = auth.uid() and m.user_a = p_other))
$$;

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------
alter table vibes enable row level security;
alter table interests enable row level security;
alter table prompts enable row level security;
alter table venues enable row level security;
alter table venue_spots enable row level security;
alter table venue_offers enable row level security;
alter table preset_messages enable row level security;
alter table profiles enable row level security;
alter table photos enable row level security;
alter table user_vibes enable row level security;
alter table user_interests enable row level security;
alter table profile_prompts enable row level security;
alter table favourite_spots enable row level security;
alter table meetups enable row level security;
alter table seats enable row level security;
alter table arrivals enable row level security;
alter table proximity_tokens enable row level security;
alter table met_taps enable row level security;
alter table met_pairs enable row level security;
alter table checkins enable row level security;
alter table decisions enable row level security;
alter table matches enable row level security;
alter table coupons enable row level security;
alter table messages enable row level security;
alter table meetup_updates enable row level security;
alter table ratings enable row level security;
alter table reports enable row level security;

-- Reference lists: read-only for signed-in users
create policy read_active on vibes           for select to authenticated using (active);
create policy read_active on interests       for select to authenticated using (active);
create policy read_active on prompts         for select to authenticated using (active);
create policy read_active on venues          for select to authenticated using (active);
create policy read_active on venue_spots     for select to authenticated using (active);
create policy read_active on venue_offers    for select to authenticated using (active);
create policy read_active on preset_messages for select to authenticated using (active);

-- Own profile only. Others are seen through public_profile() / match_profile().
create policy own_select on profiles for select to authenticated using (id = auth.uid());
create policy own_insert on profiles for insert to authenticated
  with check (id = auth.uid() and verified_at is null and strikes = 0 and banned_until is null and host_score is null);
create policy own_update on profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

create policy own_all on photos          for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own_all on user_vibes      for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own_all on user_interests  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own_all on profile_prompts for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own_all on favourite_spots for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Meetups are readable (for realtime seat counts); all writes go through functions.
create policy read_meetups on meetups for select to authenticated using (true);
create policy own_seats on seats for select to authenticated
  using (user_id = auth.uid() or exists (select 1 from meetups m where m.id = seats.meetup_id and m.host_id = auth.uid()));

create policy own_arrival on arrivals for select to authenticated using (user_id = auth.uid());
create policy own_decisions on decisions for select to authenticated using (from_user = auth.uid());
create policy my_matches on matches for select to authenticated using (auth.uid() in (user_a, user_b));
create policy my_coupons on coupons for select to authenticated
  using (exists (select 1 from matches m where m.id = coupons.match_id and auth.uid() in (m.user_a, m.user_b)));

-- Chat exists only after a mutual Connect
create policy chat_read on messages for select to authenticated
  using (exists (select 1 from matches m where m.id = messages.match_id and auth.uid() in (m.user_a, m.user_b)));
create policy chat_send on messages for insert to authenticated
  with check (sender_id = auth.uid()
              and exists (select 1 from matches m where m.id = messages.match_id and auth.uid() in (m.user_a, m.user_b)));

-- Preset updates: members can read (for realtime); sending only via send_update()
create policy member_read on meetup_updates for select to authenticated
  using (exists (select 1 from seats s where s.meetup_id = meetup_updates.meetup_id
                   and s.user_id = auth.uid() and s.state = 'confirmed'));

create policy own_rating on ratings for insert to authenticated
  with check (user_id = auth.uid() and exists (select 1 from checkins c where c.meetup_id = ratings.meetup_id and c.user_id = auth.uid()));
create policy own_report on reports for insert to authenticated with check (reporter_id = auth.uid());

-- ---------------------------------------------------------------------------
-- Function permissions
-- ---------------------------------------------------------------------------
revoke execute on all functions in schema public from public, anon;

grant execute on function
  mask_name(text), contains_contact_info(text), age_years(date),
  create_meetup(int, int, int, timestamptz, int, text, boolean, int, int),
  request_seat(uuid), host_decide_seat(uuid, boolean), cancel_my_seat(uuid), cancel_meetup(uuid),
  shrink_meetup(uuid, int),
  feed_meetups(double precision, double precision, int, int, boolean, int),
  map_venues(double precision, double precision, double precision, double precision, int, boolean),
  public_profile(uuid), send_update(uuid, text, uuid), meetup_updates_feed(uuid),
  record_arrival(uuid, double precision, double precision), inside_venue(uuid, double precision, double precision),
  arrived_members(uuid), can_tap_talk(uuid),
  issue_proximity_token(uuid, text), tap_met(uuid, text), talk_timer(uuid),
  set_decision(uuid, uuid, decision_t), record_leave(uuid), my_results(uuid), match_profile(uuid)
to authenticated;

-- Service role only (payments webhook, cron)
grant execute on function confirm_seat(uuid), promote_waitlist(uuid, gender_t), close_arrivals(uuid),
  process_results(uuid), add_strike(uuid, int), refresh_meetup_status(uuid) to service_role;

-- ---------------------------------------------------------------------------
-- Realtime: seat counts, preset updates and chat push live to the app
-- ---------------------------------------------------------------------------
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table meetups, meetup_updates, messages;
  end if;
end $$;

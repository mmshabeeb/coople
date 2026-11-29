-- Coople Phase 6: Post-meetup chat/profile/my-meetups, Safety centre, Live trip, Reports, Spot alerts & Push tokens

set search_path = public, extensions;

-- ---------------------------------------------------------------------------
-- 1. Spot alert preferences & 3-per-day cap
-- ---------------------------------------------------------------------------
insert into app_settings (key, value) values
  ('spot_alert_max_per_day', '3'::jsonb)
on conflict (key) do update set value = excluded.value;

alter table favourite_spots
  add column if not exists format_pref text not null default 'any'
    check (format_pref in ('any', 'one_on_one', 'group')),
  add column if not exists time_prefs text[] not null default array['morning','evening'];

create table if not exists spot_alert_logs (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references profiles(id) on delete cascade,
  meetup_id  uuid not null references meetups(id) on delete cascade,
  venue_id   int not null references venues(id) on delete cascade,
  sent_at    timestamptz not null default now(),
  unique (user_id, meetup_id)
);
alter table spot_alert_logs enable row level security;
create policy own_alert_logs on spot_alert_logs for select to authenticated
  using (user_id = auth.uid());

create or replace function set_spot_alert_prefs(
  p_venue_id int,
  p_notify boolean,
  p_format_pref text default 'any',
  p_time_prefs text[] default array['morning','evening']
) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if p_format_pref not in ('any', 'one_on_one', 'group') then
    raise exception 'Invalid alert format preference';
  end if;
  insert into favourite_spots (user_id, venue_id, notify, format_pref, time_prefs)
  values (auth.uid(), p_venue_id, p_notify, p_format_pref, coalesce(p_time_prefs, array['morning','evening']))
  on conflict (user_id, venue_id) do update
    set notify = excluded.notify,
        format_pref = excluded.format_pref,
        time_prefs = excluded.time_prefs;
end $$;

create or replace function eligible_spot_alert_users(p_meetup uuid)
returns table (user_id uuid, first_name text, format_pref text)
language sql stable security definer set search_path = public, extensions as $$
  with target as (
    select m.id, m.host_id, m.venue_id, m.size_per_gender, m.starts_at, m.status,
           (select count(*) from seats s where s.meetup_id = m.id and s.gender = 'man' and s.state = 'confirmed') as men_conf,
           (select count(*) from seats s where s.meetup_id = m.id and s.gender = 'woman' and s.state = 'confirmed') as women_conf,
           case when extract(hour from m.starts_at at time zone 'Asia/Kolkata') < 14 then 'morning' else 'evening' end as time_bucket
      from meetups m
     where m.id = p_meetup
  ),
  lim as (
    select app_setting_int('spot_alert_max_per_day', 3) as max_daily
  )
  select p.id, p.first_name, fs.format_pref
    from target t
    join favourite_spots fs on fs.venue_id = t.venue_id and fs.notify = true
    join profiles p on p.id = fs.user_id
    cross join lim
   where t.status = 'open'
     and p.id <> t.host_id
     and p.banned_until is null
     and not are_kept_apart(p.id, t.host_id)
     -- Only fire when a seat is open for the user's gender
     and ((p.gender = 'man' and t.men_conf < t.size_per_gender)
       or (p.gender = 'woman' and t.women_conf < t.size_per_gender))
     -- Format and time preference match
     and (fs.format_pref = 'any'
       or (fs.format_pref = 'one_on_one' and t.size_per_gender = 1)
       or (fs.format_pref = 'group' and t.size_per_gender > 1))
     and t.time_bucket = any(fs.time_prefs)
     -- Never alert twice for the same meetup
     and not exists (
       select 1 from spot_alert_logs l where l.user_id = p.id and l.meetup_id = t.id
     )
     -- Enforce daily alert cap per user (IST calendar day)
     and (
       select count(*) from spot_alert_logs l
        where l.user_id = p.id
          and (l.sent_at at time zone 'Asia/Kolkata')::date = (now() at time zone 'Asia/Kolkata')::date
     ) < lim.max_daily;
$$;

create or replace function dispatch_spot_alert(p_user uuid, p_meetup uuid)
returns boolean
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_venue int;
  v_eligible boolean;
begin
  select exists(select 1 from eligible_spot_alert_users(p_meetup) e where e.user_id = p_user)
    into v_eligible;
  if not v_eligible then
    return false;
  end if;

  select venue_id into v_venue from meetups where id = p_meetup;
  insert into spot_alert_logs (user_id, meetup_id, venue_id)
  values (p_user, p_meetup, v_venue)
  on conflict (user_id, meetup_id) do nothing;
  return found;
end $$;

-- ---------------------------------------------------------------------------
-- 2. Safety settings, Trusted contact, Live trips, SOS, Reports & Blocks
-- ---------------------------------------------------------------------------
alter table profiles
  add column if not exists share_live_trip boolean not null default true,
  add column if not exists safe_check_enabled boolean not null default true,
  add column if not exists hide_near_home boolean not null default false,
  add column if not exists trusted_contact_name text,
  add column if not exists trusted_contact_phone text;

create table if not exists live_trips (
  id                uuid primary key default gen_random_uuid(),
  user_id           uuid not null references profiles(id) on delete cascade,
  meetup_id         uuid not null references meetups(id) on delete cascade,
  share_token       text not null default encode(extensions.gen_random_bytes(12), 'hex'),
  status            text not null default 'active'
                      check (status in ('active', 'safe_confirmed', 'sos_triggered', 'ended')),
  started_at        timestamptz not null default now(),
  expires_at        timestamptz not null,
  safe_confirmed_at timestamptz,
  unique (user_id, meetup_id)
);
alter table live_trips enable row level security;
create policy own_trips on live_trips for select to authenticated
  using (user_id = auth.uid());

create table if not exists sos_events (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references profiles(id) on delete cascade,
  meetup_id   uuid references meetups(id) on delete set null,
  is_test     boolean not null default false,
  created_at  timestamptz not null default now()
);
alter table sos_events enable row level security;
create policy own_sos on sos_events for select to authenticated
  using (user_id = auth.uid());

create or replace function my_safety_summary()
returns table (
  open_to_invites boolean,
  share_live_trip boolean,
  safe_check_enabled boolean,
  hide_near_home boolean,
  trusted_contact_name text,
  trusted_contact_phone text,
  strikes int,
  meetups_attended int,
  host_score numeric,
  blocked_count int,
  active_trip_meetup_id uuid,
  active_trip_token text
)
language sql stable security definer set search_path = public, extensions as $$
  select
    p.open_to_invites,
    p.share_live_trip,
    p.safe_check_enabled,
    p.hide_near_home,
    p.trusted_contact_name,
    p.trusted_contact_phone,
    p.strikes,
    (select count(*)::int from checkins c where c.user_id = p.id),
    p.host_score,
    (select count(*)::int from blocks b where b.blocker_id = p.id),
    (select lt.meetup_id from live_trips lt where lt.user_id = p.id and lt.status = 'active' and lt.expires_at > now() order by lt.started_at desc limit 1),
    (select lt.share_token from live_trips lt where lt.user_id = p.id and lt.status = 'active' and lt.expires_at > now() order by lt.started_at desc limit 1)
  from profiles p
  where p.id = auth.uid();
$$;

create or replace function update_safety_settings(
  p_open_to_invites boolean default null,
  p_share_live_trip boolean default null,
  p_safe_check_enabled boolean default null,
  p_hide_near_home boolean default null,
  p_trusted_contact_name text default null,
  p_trusted_contact_phone text default null
) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  update profiles
     set open_to_invites = coalesce(p_open_to_invites, open_to_invites),
         share_live_trip = coalesce(p_share_live_trip, share_live_trip),
         safe_check_enabled = coalesce(p_safe_check_enabled, safe_check_enabled),
         hide_near_home = coalesce(p_hide_near_home, hide_near_home),
         trusted_contact_name = coalesce(p_trusted_contact_name, trusted_contact_name),
         trusted_contact_phone = coalesce(p_trusted_contact_phone, trusted_contact_phone)
   where id = auth.uid();
end $$;

create or replace function start_live_trip(p_meetup uuid)
returns text
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_token text;
  v_ends timestamptz;
begin
  select starts_at + interval '2 hours' into v_ends from meetups where id = p_meetup;
  if not found then
    raise exception 'Meetup not found';
  end if;
  insert into live_trips (user_id, meetup_id, expires_at)
  values (auth.uid(), p_meetup, greatest(now() + interval '1 hour', v_ends))
  on conflict (user_id, meetup_id) do update
    set status = 'active',
        expires_at = greatest(live_trips.expires_at, now() + interval '1 hour')
  returning share_token into v_token;
  return v_token;
end $$;

create or replace function confirm_im_safe(p_meetup uuid)
returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  update live_trips
     set status = 'safe_confirmed',
         safe_confirmed_at = now()
   where user_id = auth.uid() and meetup_id = p_meetup;
end $$;

create or replace function trigger_sos(p_meetup uuid default null, p_is_test boolean default false)
returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_id uuid;
begin
  insert into sos_events (user_id, meetup_id, is_test)
  values (auth.uid(), p_meetup, coalesce(p_is_test, false))
  returning id into v_id;

  if not coalesce(p_is_test, false) and p_meetup is not null then
    update live_trips
       set status = 'sos_triggered'
     where user_id = auth.uid() and meetup_id = p_meetup;
  end if;
  return v_id;
end $$;

create or replace function file_report(
  p_reported_id uuid,
  p_reason text,
  p_details text default null,
  p_meetup_id uuid default null,
  p_urgent boolean default false
) returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_id uuid;
  v_distinct int;
begin
  if p_reported_id = auth.uid() then
    raise exception 'Cannot report yourself';
  end if;

  insert into reports (reporter_id, reported_id, meetup_id, reason, details, urgent)
  values (auth.uid(), p_reported_id, p_meetup_id, p_reason, p_details, coalesce(p_urgent, false))
  returning id into v_id;

  -- Keep both accounts apart immediately
  insert into blocks (blocker_id, blocked_id)
  values (auth.uid(), p_reported_id)
  on conflict do nothing;

  -- Spec rule: 2 separate safety reports = account paused while we check
  select count(distinct reporter_id)
    into v_distinct
    from reports
   where reported_id = p_reported_id and status = 'open';

  if v_distinct >= 2 then
    update profiles
       set banned_until = greatest(coalesce(banned_until, now()), now() + interval '7 days'),
           open_to_invites = false
     where id = p_reported_id;
  end if;

  return v_id;
end $$;

create or replace function block_user(p_blocked_id uuid) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if p_blocked_id = auth.uid() then return; end if;
  insert into blocks (blocker_id, blocked_id)
  values (auth.uid(), p_blocked_id)
  on conflict do nothing;
end $$;

create or replace function unblock_user(p_blocked_id uuid) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  delete from blocks where blocker_id = auth.uid() and blocked_id = p_blocked_id;
end $$;

create or replace function my_blocked_users()
returns table (user_id uuid, masked_name text, blocked_at timestamptz)
language sql stable security definer set search_path = public, extensions as $$
  select b.blocked_id, mask_name(p.first_name), b.created_at
    from blocks b
    join profiles p on p.id = b.blocked_id
   where b.blocker_id = auth.uid()
   order by b.created_at desc;
$$;

-- ---------------------------------------------------------------------------
-- 3. Post-meetup Matches, Chat header, My Meetups & Full Profile
-- ---------------------------------------------------------------------------
create or replace function match_chat_header(p_match_id uuid)
returns table (
  match_id uuid,
  meetup_id uuid,
  other_user_id uuid,
  other_first_name text,
  other_age int,
  vibe text,
  venue_name text,
  starts_at timestamptz,
  coupon_code text,
  coupon_offer text,
  coupon_expires_at timestamptz,
  coupon_redeemed_at timestamptz
)
language sql stable security definer set search_path = public, extensions as $$
  select
    m.id as match_id,
    m.meetup_id,
    case when m.user_a = auth.uid() then m.user_b else m.user_a end as other_user_id,
    p.first_name as other_first_name,
    age_years(p.dob) as other_age,
    v.name as vibe,
    vn.name as venue_name,
    mu.starts_at,
    c.code as coupon_code,
    c.offer_text as coupon_offer,
    c.expires_at as coupon_expires_at,
    c.redeemed_at as coupon_redeemed_at
  from matches m
  join meetups mu on mu.id = m.meetup_id
  join vibes v on v.id = mu.vibe_id
  join venues vn on vn.id = mu.venue_id
  join profiles p on p.id = (case when m.user_a = auth.uid() then m.user_b else m.user_a end)
  left join coupons c on c.match_id = m.id
  where m.id = p_match_id
    and auth.uid() in (m.user_a, m.user_b);
$$;

create or replace function my_matches_list()
returns table (
  match_id uuid,
  meetup_id uuid,
  other_user_id uuid,
  other_first_name text,
  other_age int,
  vibe text,
  venue_name text,
  last_message text,
  last_message_at timestamptz,
  coupon_code text
)
language sql stable security definer set search_path = public, extensions as $$
  select
    m.id as match_id,
    m.meetup_id,
    p.id as other_user_id,
    p.first_name as other_first_name,
    age_years(p.dob) as other_age,
    v.name as vibe,
    vn.name as venue_name,
    (select msg.body from messages msg where msg.match_id = m.id order by msg.created_at desc limit 1) as last_message,
    coalesce((select msg.created_at from messages msg where msg.match_id = m.id order by msg.created_at desc limit 1), m.created_at) as last_message_at,
    c.code as coupon_code
  from matches m
  join meetups mu on mu.id = m.meetup_id
  join vibes v on v.id = mu.vibe_id
  join venues vn on vn.id = mu.venue_id
  join profiles p on p.id = (case when m.user_a = auth.uid() then m.user_b else m.user_a end)
  left join coupons c on c.match_id = m.id
  where auth.uid() in (m.user_a, m.user_b)
    and not are_kept_apart(auth.uid(), p.id)
  order by last_message_at desc;
$$;

create or replace function my_meetups()
returns table (
  tab text,
  meetup_id uuid,
  vibe text,
  size_per_gender int,
  starts_at timestamptz,
  venue_name text,
  spot_name text,
  seat_state seat_state,
  meetup_status meetup_status,
  is_host boolean,
  pay_by timestamptz,
  confirmed_total int,
  pending_requests int,
  match_count int
)
language sql stable security definer set search_path = public, extensions as $$
  with my_rows as (
    select
      m.id as meetup_id,
      v.name as vibe,
      m.size_per_gender,
      m.starts_at,
      vn.name as venue_name,
      vs.name as spot_name,
      s.state as seat_state,
      m.status as meetup_status,
      s.is_host,
      s.offer_expires_at as pay_by,
      (select count(*)::int from seats x where x.meetup_id = m.id and x.state = 'confirmed') as confirmed_total,
      (select count(*)::int from seats x where x.meetup_id = m.id and x.state = 'requested') as pending_requests,
      (select count(*)::int from matches mt where mt.meetup_id = m.id and auth.uid() in (mt.user_a, mt.user_b)) as match_count
    from seats s
    join meetups m on m.id = s.meetup_id
    join vibes v on v.id = m.vibe_id
    join venues vn on vn.id = m.venue_id
    left join venue_spots vs on vs.id = m.spot_id
    where s.user_id = auth.uid()
      and s.state not in ('cancelled', 'no_show')
  )
  select
    case
      when meetup_status in ('done', 'cancelled') or starts_at < now() - interval '4 hours' then 'past'
      when seat_state = 'waitlisted' then 'waitlist'
      when is_host then 'hosting'
      else 'upcoming'
    end as tab,
    meetup_id, vibe, size_per_gender, starts_at, venue_name, spot_name,
    seat_state, meetup_status, is_host, pay_by, confirmed_total, pending_requests, match_count
  from my_rows
  order by starts_at asc;
$$;

create or replace function update_my_profile(
  p_home_area text default null,
  p_intent intent_t default null,
  p_languages text[] default null,
  p_free_times text[] default null,
  p_travel_km int default null,
  p_job_title text default null,
  p_height_cm int default null,
  p_diet text default null,
  p_drinks text default null,
  p_smokes text default null,
  p_religion text default null
) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  update profiles
     set home_area = coalesce(p_home_area, home_area),
         intent = coalesce(p_intent, intent),
         languages = coalesce(p_languages, languages),
         free_times = coalesce(p_free_times, free_times),
         travel_km = coalesce(p_travel_km, travel_km),
         job_title = coalesce(p_job_title, job_title),
         height_cm = coalesce(p_height_cm, height_cm),
         diet = coalesce(p_diet, diet),
         drinks = coalesce(p_drinks, drinks),
         smokes = coalesce(p_smokes, smokes),
         religion = coalesce(p_religion, religion)
   where id = auth.uid();
end $$;

-- ---------------------------------------------------------------------------
-- 4. Push notification device tokens
-- ---------------------------------------------------------------------------
create table if not exists device_tokens (
  user_id     uuid references profiles(id) on delete cascade,
  token       text not null,
  platform    text not null default 'android',
  updated_at  timestamptz not null default now(),
  primary key (user_id, token)
);
alter table device_tokens enable row level security;
create policy own_device_tokens on device_tokens for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create or replace function register_device_token(p_token text, p_platform text default 'android')
returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if length(trim(p_token)) < 8 then
    raise exception 'Invalid device token';
  end if;
  insert into device_tokens (user_id, token, platform, updated_at)
  values (auth.uid(), trim(p_token), coalesce(p_platform, 'android'), now())
  on conflict (user_id, token) do update set updated_at = now(), platform = excluded.platform;
end $$;

grant execute on function
  set_spot_alert_prefs(int, boolean, text, text[]),
  my_safety_summary(),
  update_safety_settings(boolean, boolean, boolean, boolean, text, text),
  start_live_trip(uuid),
  confirm_im_safe(uuid),
  trigger_sos(uuid, boolean),
  file_report(uuid, text, text, uuid, boolean),
  block_user(uuid),
  unblock_user(uuid),
  my_blocked_users(),
  match_chat_header(uuid),
  my_matches_list(),
  my_meetups(),
  update_my_profile(text, intent_t, text[], text[], int, text, int, text, text, text, text),
  register_device_token(text, text)
to authenticated;

grant execute on function
  eligible_spot_alert_users(uuid),
  dispatch_spot_alert(uuid, uuid)
to service_role;

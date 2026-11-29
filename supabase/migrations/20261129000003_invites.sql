-- Coople: "Find your Coople" host invites + the Request box
-- A 1+1 host can search for people who fit the meetup and invite up to 3 at a time.
-- An accepted invite follows the same path as an accepted request:
-- approved -> 15 minutes to pay the deposit -> confirmed (seat closes, others go to the waitlist).

set search_path = public, extensions;

-- ---------------------------------------------------------------------------
-- Profile settings and blocks
-- ---------------------------------------------------------------------------
alter table profiles
  add column open_to_invites boolean not null default false,   -- only these people appear in search
  add column home_geo geography(point, 4326);                   -- approximate; used only to hide people near home

create table blocks (
  blocker_id  uuid references profiles(id) on delete cascade,
  blocked_id  uuid references profiles(id) on delete cascade,
  created_at  timestamptz not null default now(),
  primary key (blocker_id, blocked_id)
);
alter table blocks enable row level security;
create policy own_blocks on blocks for all to authenticated
  using (blocker_id = auth.uid()) with check (blocker_id = auth.uid());

create type invite_status as enum ('pending', 'accepted', 'declined', 'cancelled', 'expired');

create table invites (
  id           uuid primary key default gen_random_uuid(),
  meetup_id    uuid not null references meetups(id) on delete cascade,
  host_id      uuid not null references profiles(id),
  invitee_id   uuid not null references profiles(id),
  status       invite_status not null default 'pending',
  created_at   timestamptz not null default now(),
  responded_at timestamptz,
  expires_at   timestamptz not null,
  unique (meetup_id, invitee_id)
);
create index invites_invitee_idx on invites (invitee_id, status);
create index invites_host_idx on invites (host_id, created_at);
alter table invites enable row level security;
-- Read-only for the two people involved; all writes go through functions.
create policy invite_parties on invites for select to authenticated
  using (auth.uid() in (host_id, invitee_id));

-- People who must never see each other in search or invites
create or replace function are_kept_apart(a uuid, b uuid) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select exists (select 1 from blocks where (blocker_id = a and blocked_id = b) or (blocker_id = b and blocked_id = a))
      or exists (select 1 from reports where (reporter_id = a and reported_id = b) or (reporter_id = b and reported_id = a))
$$;

-- Which free-time slot a start time falls in (Asia/Kolkata)
create or replace function time_slot(p_at timestamptz) returns text
language sql immutable as $$
  select case
    when extract(isodow from p_at at time zone 'Asia/Kolkata') in (6, 7) then 'weekend'
    when (p_at at time zone 'Asia/Kolkata')::time < '12:00' then 'weekday_morning'
    else 'weekday_evening'
  end
$$;

-- Can this host send invites right now? Returns null if yes, else the reason.
create or replace function invite_block_reason(p_host uuid) returns text
language sql stable security definer set search_path = public, extensions as $$
  select case
    when p.verified_at is null then 'Verify your selfie and ID first'
    when p.strikes > 0 then 'Invites unlock again when you have no strikes'
    when p.banned_until is not null and p.banned_until > now() then 'Your account is paused'
    when not exists (select 1 from checkins c where c.user_id = p.id) then 'Attend one meetup first to unlock invites'
    when exists (select 1 from reports r where r.reported_id = p.id and r.status = 'open') then 'Invites are paused while a report is reviewed'
    when (select count(*) from invites i where i.host_id = p.id and i.status = 'declined'
            and i.responded_at > now() - interval '7 days') >= 15 then 'Invites paused: too many declined this week'
    else null
  end
  from profiles p where p.id = p_host
$$;

-- ---------------------------------------------------------------------------
-- Find your Coople: people who fit THIS meetup. Masked names, no photos.
-- ---------------------------------------------------------------------------
create or replace function find_coople(p_meetup uuid, p_limit int default 20)
returns table (
  user_id uuid, name text, age int, verified boolean, host_score numeric, meetups_attended int, no_shows int,
  shared_vibes text[], likes_this_spot boolean, free_then boolean, shared_interests int, already_invited invite_status
)
language plpgsql stable security definer set search_path = public, extensions as $$
declare m meetups; ve venues; want gender_t; slot text;
begin
  select * into m from meetups where id = p_meetup;
  if m.id is null or m.host_id is distinct from auth.uid() then
    raise exception 'Only the host can search for this meetup' using errcode = 'P0001';
  end if;
  if m.size_per_gender <> 1 then
    raise exception 'Find your Coople is for 1+1 meetups' using errcode = 'P0001';
  end if;
  select * into ve from venues where id = m.venue_id;
  select case gender when 'man' then 'woman' else 'man' end::gender_t into want from profiles where id = m.host_id;
  slot := time_slot(m.starts_at);

  return query
  with cand as (
    select p.*,
           array(select v.name from user_vibes a join user_vibes b on b.vibe_id = a.vibe_id and b.user_id = m.host_id
                   join vibes v on v.id = a.vibe_id where a.user_id = p.id order by v.name) sv,
           exists (select 1 from favourite_spots f where f.user_id = p.id and f.venue_id = m.venue_id) fav,
           slot = any (p.free_times) freet,
           (select count(*) from user_interests a join user_interests b on b.interest_id = a.interest_id and b.user_id = m.host_id
             where a.user_id = p.id)::int si,
           exists (select 1 from user_vibes uv where uv.user_id = p.id and uv.vibe_id = m.vibe_id) has_vibe
      from profiles p
     where p.gender = want
       and p.open_to_invites
       and p.verified_at is not null
       and (p.banned_until is null or p.banned_until < now())
       and age_years(p.dob) between m.min_age and m.max_age
       and p.id <> m.host_id
       and not are_kept_apart(m.host_id, p.id)
       -- never show people who live within 1 km of the host (neighbours, family, exes)
       and not (p.home_geo is not null
                and exists (select 1 from profiles h where h.id = m.host_id and h.home_geo is not null
                              and st_dwithin(h.home_geo, p.home_geo, 1000)))
       -- within the person's own travel distance, when we know where they live
       and (p.home_geo is null or st_dwithin(p.home_geo, ve.geo, p.travel_km * 1000))
       and not exists (select 1 from seats s where s.meetup_id = p_meetup and s.user_id = p.id)
  )
  select c.id, mask_name(c.first_name), age_years(c.dob), true, c.host_score,
         (select count(*) from checkins ck where ck.user_id = c.id)::int,
         (select count(*) from seats s2 where s2.user_id = c.id and s2.state = 'no_show')::int,
         c.sv, c.fav, c.freet, c.si,
         (select i.status from invites i where i.meetup_id = p_meetup and i.invitee_id = c.id)
    from cand c
   where c.has_vibe or c.fav
   order by (c.fav::int * 3 + c.has_vibe::int * 2 + c.freet::int * 2 + least(c.si, 5)) desc,
            c.host_score desc nulls last
   limit p_limit;
end $$;

-- ---------------------------------------------------------------------------
-- Send / cancel / respond
-- ---------------------------------------------------------------------------
create or replace function send_invite(p_meetup uuid, p_user uuid) returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare m meetups; reason text; new_id uuid;
begin
  select * into m from meetups where id = p_meetup for update;
  if m.id is null or m.host_id is distinct from auth.uid() then raise exception 'Only the host can invite' using errcode = 'P0001'; end if;
  if m.size_per_gender <> 1 then raise exception 'Invites are for 1+1 meetups' using errcode = 'P0001'; end if;
  if m.status <> 'open' or now() >= m.cutoff_at then raise exception 'This meetup is no longer open' using errcode = 'P0001'; end if;

  reason := invite_block_reason(auth.uid());
  if reason is not null then raise exception '%', reason using errcode = 'P0001'; end if;

  -- must be someone search would show
  if not exists (select 1 from find_coople(p_meetup, 500) f where f.user_id = p_user and f.already_invited is null) then
    raise exception 'This person is not available for this meetup' using errcode = 'P0001';
  end if;
  if (select count(*) from invites where meetup_id = p_meetup and status = 'pending') >= 3 then
    raise exception 'Up to 3 open invites at a time. Wait for answers or cancel one' using errcode = 'P0001';
  end if;
  if (select count(*) from invites where host_id = auth.uid() and created_at > now() - interval '1 day') >= 10 then
    raise exception 'Up to 10 invites a day' using errcode = 'P0001';
  end if;

  insert into invites (meetup_id, host_id, invitee_id, expires_at)
  values (p_meetup, auth.uid(), p_user, m.cutoff_at)
  returning id into new_id;
  return new_id;
end $$;

create or replace function cancel_invite(p_invite uuid) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  update invites set status = 'cancelled', responded_at = now()
   where id = p_invite and host_id = auth.uid() and status = 'pending';
  if not found then raise exception 'No open invite to cancel' using errcode = 'P0001'; end if;
end $$;

-- Accept = same as a host accepting a request: seat 'approved', 15 minutes to pay.
-- Decline is silent: the host only sees "Not available".
create or replace function respond_invite(p_invite uuid, p_accept boolean) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare iv invites; m meetups; p profiles := me_profile(); taken int; active_seats int; result seat_state;
begin
  select * into iv from invites where id = p_invite and invitee_id = p.id for update;
  if iv.id is null then raise exception 'Invite not found' using errcode = 'P0001'; end if;
  if iv.status <> 'pending' then raise exception 'This invite is no longer open' using errcode = 'P0001'; end if;
  select * into m from meetups where id = iv.meetup_id for update;

  if not p_accept then
    update invites set status = 'declined', responded_at = now() where id = iv.id;
    return 'declined';
  end if;

  perform assert_can_meet(p);
  if now() >= iv.expires_at or m.status not in ('open', 'full') then
    update invites set status = 'expired', responded_at = now() where id = iv.id;
    raise exception 'This invite has expired' using errcode = 'P0001';
  end if;
  select count(*) into active_seats from seats s join meetups mm on mm.id = s.meetup_id
   where s.user_id = p.id and not s.is_host and s.state in ('requested', 'approved', 'confirmed')
     and mm.starts_at > now() and mm.status in ('open', 'full');
  if active_seats >= 3 then raise exception 'You can hold up to 3 upcoming seats' using errcode = 'P0001'; end if;

  select count(*) into taken from seats where meetup_id = m.id and gender = p.gender and state = 'confirmed';
  result := case when taken >= m.size_per_gender then 'waitlisted' else 'approved' end;

  insert into seats (meetup_id, user_id, gender, state, offer_expires_at)
  values (m.id, p.id, p.gender, result, case when result = 'approved' then now() + interval '15 minutes' end)
  on conflict (meetup_id, user_id) do update
     set state = excluded.state, offer_expires_at = excluded.offer_expires_at;
  update invites set status = 'accepted', responded_at = now() where id = iv.id;
  return case result when 'approved' then 'pay_deposit' else 'waitlisted' end;
end $$;

-- When a seat is confirmed, close the other open invites for that meetup.
create or replace function trg_close_invites_on_full() returns trigger
language plpgsql security definer set search_path = public, extensions as $$
begin
  if new.status = 'full' and old.status is distinct from 'full' then
    update invites set status = 'expired', responded_at = now() where meetup_id = new.id and status = 'pending';
  end if;
  if new.status = 'cancelled' then
    update invites set status = 'cancelled', responded_at = now() where meetup_id = new.id and status = 'pending';
  end if;
  return new;
end $$;
create trigger meetups_close_invites after update of status on meetups
  for each row execute function trg_close_invites_on_full();

-- ---------------------------------------------------------------------------
-- Request box: everything waiting for my answer, in one list
-- ---------------------------------------------------------------------------
create or replace function request_box()
returns table (
  kind text,            -- invite_received | request_received | pay_deposit | invite_sent
  item_id uuid,         -- invite id or seat id
  meetup_id uuid, vibe text, venue_name text, spot_name text, starts_at timestamptz, size_per_gender int,
  person_name text, person_age int, shared_vibes text[], status text, expires_at timestamptz, created_at timestamptz
)
language sql stable security definer set search_path = public, extensions as $$
  -- invites I received
  select 'invite_received', i.id, m.id, v.name, ve.name, sp.name, m.starts_at, m.size_per_gender,
         mask_name(h.first_name), age_years(h.dob),
         array(select vv.name from user_vibes a join user_vibes b on b.vibe_id = a.vibe_id and b.user_id = h.id
                 join vibes vv on vv.id = a.vibe_id where a.user_id = auth.uid()),
         i.status::text, i.expires_at, i.created_at
    from invites i join meetups m on m.id = i.meetup_id join vibes v on v.id = m.vibe_id
    join venues ve on ve.id = m.venue_id left join venue_spots sp on sp.id = m.spot_id
    join profiles h on h.id = i.host_id
   where i.invitee_id = auth.uid() and (i.status = 'pending' or i.responded_at > now() - interval '2 days')
  union all
  -- requests waiting for me as host
  select 'request_received', s.id, m.id, v.name, ve.name, sp.name, m.starts_at, m.size_per_gender,
         mask_name(r.first_name), age_years(r.dob),
         array(select vv.name from user_vibes a join user_vibes b on b.vibe_id = a.vibe_id and b.user_id = auth.uid()
                 join vibes vv on vv.id = a.vibe_id where a.user_id = r.id),
         s.state::text, m.cutoff_at, s.created_at
    from seats s join meetups m on m.id = s.meetup_id join vibes v on v.id = m.vibe_id
    join venues ve on ve.id = m.venue_id left join venue_spots sp on sp.id = m.spot_id
    join profiles r on r.id = s.user_id
   where m.host_id = auth.uid() and s.state = 'requested' and m.status in ('open', 'full')
  union all
  -- my seats waiting for a deposit (accepted request, accepted invite, or waitlist offer)
  select 'pay_deposit', s.id, m.id, v.name, ve.name, sp.name, m.starts_at, m.size_per_gender,
         mask_name(h.first_name), age_years(h.dob), '{}'::text[], s.state::text, s.offer_expires_at, s.created_at
    from seats s join meetups m on m.id = s.meetup_id join vibes v on v.id = m.vibe_id
    join venues ve on ve.id = m.venue_id left join venue_spots sp on sp.id = m.spot_id
    join profiles h on h.id = m.host_id
   where s.user_id = auth.uid() and s.state = 'approved'
  union all
  -- invites I sent (declined shows as not_available)
  select 'invite_sent', i.id, m.id, v.name, ve.name, sp.name, m.starts_at, m.size_per_gender,
         mask_name(p.first_name), age_years(p.dob), '{}'::text[],
         case i.status when 'declined' then 'not_available' else i.status::text end, i.expires_at, i.created_at
    from invites i join meetups m on m.id = i.meetup_id join vibes v on v.id = m.vibe_id
    join venues ve on ve.id = m.venue_id left join venue_spots sp on sp.id = m.spot_id
    join profiles p on p.id = i.invitee_id
   where i.host_id = auth.uid() and m.starts_at > now() - interval '1 day'
   order by 14 desc
$$;

-- ---------------------------------------------------------------------------
-- Permissions and realtime
-- ---------------------------------------------------------------------------
revoke execute on function are_kept_apart(uuid, uuid), invite_block_reason(uuid), trg_close_invites_on_full() from public, anon, authenticated;
grant execute on function time_slot(timestamptz), find_coople(uuid, int), send_invite(uuid, uuid),
  cancel_invite(uuid), respond_invite(uuid, boolean), request_box() to authenticated;
grant execute on function are_kept_apart(uuid, uuid), invite_block_reason(uuid) to service_role;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table invites, seats;
  end if;
end $$;

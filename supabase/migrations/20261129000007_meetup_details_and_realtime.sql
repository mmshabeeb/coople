-- Coople Phase 3: Meetup detail, masked seat roster, and Find your Coople quota summary.
set search_path = public, extensions;

create or replace function meetup_detail(p_meetup uuid)
returns table (
  meetup_id uuid,
  vibe_id int,
  vibe text,
  vibe_icon text,
  venue_id int,
  venue_name text,
  venue_area text,
  spot_id int,
  spot_name text,
  starts_at timestamptz,
  cutoff_at timestamptz,
  size_per_gender int,
  note text,
  approve_each boolean,
  min_age int,
  max_age int,
  talk_minutes int,
  status meetup_status,
  is_host boolean,
  host_name text,
  host_age int,
  host_verified boolean,
  host_score numeric,
  host_no_shows int,
  my_seat_id uuid,
  my_seat_state seat_state,
  my_offer_expires_at timestamptz,
  men_confirmed int,
  women_confirmed int,
  men_waitlisted int,
  women_waitlisted int,
  my_gender gender_t,
  deposit_inr int
)
language sql stable security definer set search_path = public, extensions as $$
  with me as (select gender from profiles where id = auth.uid()),
  my_s as (select id, state, offer_expires_at from seats where meetup_id = p_meetup and user_id = auth.uid())
  select m.id,
         v.id,
         v.name,
         v.icon,
         ve.id,
         ve.name,
         ve.area,
         sp.id,
         sp.name,
         m.starts_at,
         m.cutoff_at,
         m.size_per_gender,
         m.note,
         m.approve_each,
         m.min_age,
         m.max_age,
         m.talk_minutes,
         m.status,
         m.host_id = auth.uid(),
         mask_name(h.first_name),
         age_years(h.dob),
         h.verified_at is not null,
         h.host_score,
         (select count(*)::int from seats ns where ns.user_id = h.id and ns.state = 'no_show'),
         (select id from my_s),
         (select state from my_s),
         (select offer_expires_at from my_s),
         (select count(*)::int from seats s where s.meetup_id = m.id and s.gender = 'man' and s.state = 'confirmed'),
         (select count(*)::int from seats s where s.meetup_id = m.id and s.gender = 'woman' and s.state = 'confirmed'),
         (select count(*)::int from seats s where s.meetup_id = m.id and s.gender = 'man' and s.state = 'waitlisted'),
         (select count(*)::int from seats s where s.meetup_id = m.id and s.gender = 'woman' and s.state = 'waitlisted'),
         (select gender from me),
         app_setting_int('deposit_inr', 99)
    from meetups m
    join vibes v on v.id = m.vibe_id
    join venues ve on ve.id = m.venue_id
    left join venue_spots sp on sp.id = m.spot_id
    join profiles h on h.id = m.host_id
   where m.id = p_meetup
$$;

create or replace function meetup_seats_view(p_meetup uuid)
returns table (
  seat_id uuid,
  user_id uuid,
  name text,
  age int,
  gender gender_t,
  state seat_state,
  is_host boolean,
  verified boolean,
  host_score numeric,
  meetups_attended int,
  no_shows int,
  shared_vibes text[]
)
language sql stable security definer set search_path = public, extensions as $$
  with m as (select host_id from meetups where id = p_meetup)
  select s.id,
         p.id,
         mask_name(p.first_name),
         age_years(p.dob),
         s.gender,
         s.state,
         s.is_host,
         p.verified_at is not null,
         p.host_score,
         (select count(*)::int from checkins ck where ck.user_id = p.id),
         (select count(*)::int from seats ns where ns.user_id = p.id and ns.state = 'no_show'),
         array(
           select vv.name
             from user_vibes a
             join user_vibes b on b.vibe_id = a.vibe_id and b.user_id = auth.uid()
             join vibes vv on vv.id = a.vibe_id
            where a.user_id = p.id
            order by vv.name
         )
    from seats s
    join profiles p on p.id = s.user_id
   where s.meetup_id = p_meetup
     and (
       s.state = 'confirmed'
       or s.user_id = auth.uid()
       or (
         (select host_id from m) = auth.uid()
         and s.state in ('requested', 'approved', 'waitlisted')
       )
     )
   order by s.is_host desc, s.confirmed_at nulls last, s.created_at
$$;

create or replace function invite_quota_status(p_meetup uuid)
returns table (
  open_for_meetup int,
  max_for_meetup int,
  sent_today int,
  max_per_day int,
  block_reason text
)
language sql stable security definer set search_path = public, extensions as $$
  select (select count(*)::int from invites where meetup_id = p_meetup and status = 'pending'),
         app_setting_int('invite_max_open_per_meetup', 3),
         (select count(*)::int from invites where host_id = auth.uid() and created_at > now() - interval '1 day'),
         app_setting_int('invite_max_per_day', 10),
         invite_block_reason(auth.uid())
$$;

grant execute on function
  meetup_detail(uuid),
  meetup_seats_view(uuid),
  invite_quota_status(uuid)
to authenticated;

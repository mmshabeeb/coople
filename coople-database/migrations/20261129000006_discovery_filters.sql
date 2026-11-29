-- Coople Phase 2: Extended discovery filters for feed_meetups & map_venues,
-- plus Home context and Spot page helpers.
set search_path = public, extensions;

-- Helper: matches time-of-day bucket in Asia/Kolkata
create or replace function matches_time_of_day(p_at timestamptz, p_bucket text) returns boolean
language sql immutable as $$
  select case coalesce(p_bucket, '')
    when '' then true
    when 'early_morning' then (p_at at time zone 'Asia/Kolkata')::time >= '05:00' and (p_at at time zone 'Asia/Kolkata')::time < '09:00'
    when 'afternoon'     then (p_at at time zone 'Asia/Kolkata')::time >= '12:00' and (p_at at time zone 'Asia/Kolkata')::time < '17:00'
    when 'evening'       then (p_at at time zone 'Asia/Kolkata')::time >= '17:00' and (p_at at time zone 'Asia/Kolkata')::time < '21:00'
    when 'night'         then (p_at at time zone 'Asia/Kolkata')::time >= '21:00' or  (p_at at time zone 'Asia/Kolkata')::time < '05:00'
    else true
  end
$$;

-- Helper: matches format tags ('1+1', 'small_group', 'big_group')
create or replace function matches_format(p_size int, p_formats text[]) returns boolean
language sql immutable as $$
  select p_formats is null or cardinality(p_formats) = 0 or (
    ('1+1' = any (p_formats) and p_size = 1)
    or ('small_group' = any (p_formats) and p_size between 2 and 4)
    or ('big_group' = any (p_formats) and p_size >= 5)
  )
$$;

drop function if exists feed_meetups(double precision, double precision, int, int, boolean, int);
create or replace function feed_meetups(
  p_lat double precision,
  p_lng double precision,
  p_radius_km int default 10,
  p_vibe_id int default null,
  p_seats_for_me boolean default true,
  p_limit int default 50,
  p_date_from timestamptz default null,
  p_date_to timestamptz default null,
  p_time_of_day text default null,
  p_formats text[] default null,
  p_only_my_spots boolean default false,
  p_partner_only boolean default false,
  p_min_host_score numeric default null,
  p_zero_no_shows boolean default false,
  p_min_age int default null,
  p_max_age int default null
) returns table (
  meetup_id uuid, vibe text, vibe_id int, vibe_icon text,
  venue_id int, venue_name text, venue_area text, spot_name text,
  starts_at timestamptz, size_per_gender int, men_confirmed int, women_confirmed int,
  host_name text, host_age int, host_verified boolean, host_score numeric,
  distance_m int, seat_open_for_me boolean, my_seat seat_state, partner_venue boolean
)
language sql stable security definer set search_path = public, extensions as $$
  with me as (select * from profiles where id = auth.uid()),
  pt as (select st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography g),
  base as (
    select m.*, v.name vibe_name, v.icon v_icon, ve.name ve_name, ve.area ve_area,
           ve.id ve_id, ve.partner ve_partner, sp.name sp_name,
           st_distance(ve.geo, (select g from pt))::int dist,
           (select count(*) from seats s where s.meetup_id = m.id and s.state = 'confirmed' and s.gender = 'man')::int men,
           (select count(*) from seats s where s.meetup_id = m.id and s.state = 'confirmed' and s.gender = 'woman')::int women,
           h.first_name h_name, h.dob h_dob, h.verified_at h_ver, h.host_score h_score,
           exists (select 1 from seats ns where ns.user_id = h.id and ns.state = 'no_show') h_has_no_show
      from meetups m
      join vibes v on v.id = m.vibe_id
      join venues ve on ve.id = m.venue_id
      left join venue_spots sp on sp.id = m.spot_id
      join profiles h on h.id = m.host_id
     where m.status in ('open', 'full') and m.starts_at > now()
       and st_dwithin(ve.geo, (select g from pt), p_radius_km * 1000)
       and (p_vibe_id is null or m.vibe_id = p_vibe_id)
       and (p_date_from is null or m.starts_at >= p_date_from)
       and (p_date_to is null or m.starts_at <= p_date_to)
       and matches_time_of_day(m.starts_at, p_time_of_day)
       and matches_format(m.size_per_gender, p_formats)
       and (not p_only_my_spots or exists (select 1 from favourite_spots f where f.user_id = auth.uid() and f.venue_id = ve.id))
       and (not p_partner_only or ve.partner)
       and (p_min_host_score is null or coalesce(h.host_score, 0) >= p_min_host_score)
       and (p_min_age is null or age_years(h.dob) >= p_min_age)
       and (p_max_age is null or age_years(h.dob) <= p_max_age)
  )
  select b.id, b.vibe_name, b.vibe_id, b.v_icon,
         b.ve_id, b.ve_name, b.ve_area, b.sp_name,
         b.starts_at, b.size_per_gender, b.men, b.women,
         mask_name(b.h_name), age_years(b.h_dob), b.h_ver is not null, b.h_score, b.dist,
         case (select gender from me) when 'man' then b.men < b.size_per_gender else b.women < b.size_per_gender end,
         (select state from seats s where s.meetup_id = b.id and s.user_id = auth.uid()),
         b.ve_partner
    from base b
   where (not p_zero_no_shows or not b.h_has_no_show)
     and (not p_seats_for_me
          or case (select gender from me) when 'man' then b.men < b.size_per_gender else b.women < b.size_per_gender end)
   order by
     (exists (select 1 from user_vibes uv where uv.user_id = auth.uid() and uv.vibe_id = b.vibe_id))::int
       + (exists (select 1 from favourite_spots f where f.user_id = auth.uid() and f.venue_id = b.ve_id))::int desc,
     b.dist / 1000 asc,
     b.starts_at asc
   limit p_limit
$$;

drop function if exists map_venues(double precision, double precision, double precision, double precision, int, boolean);
create or replace function map_venues(
  p_min_lng double precision,
  p_min_lat double precision,
  p_max_lng double precision,
  p_max_lat double precision,
  p_vibe_id int default null,
  p_only_my_spots boolean default false,
  p_seats_for_me boolean default true,
  p_date_from timestamptz default null,
  p_date_to timestamptz default null,
  p_time_of_day text default null,
  p_formats text[] default null,
  p_partner_only boolean default false,
  p_min_host_score numeric default null,
  p_zero_no_shows boolean default false
) returns table (
  venue_id int, name text, type text, area text, partner boolean,
  lng double precision, lat double precision,
  open_meetups int, vibe_ids int[], is_my_spot boolean
)
language sql stable security definer set search_path = public, extensions as $$
  with me as (select gender from profiles where id = auth.uid()),
  filtered as (
    select m.id, m.venue_id, m.vibe_id
      from meetups m
      join profiles h on h.id = m.host_id
     where m.status in ('open', 'full')
       and m.starts_at > now()
       and (p_vibe_id is null or m.vibe_id = p_vibe_id)
       and (p_date_from is null or m.starts_at >= p_date_from)
       and (p_date_to is null or m.starts_at <= p_date_to)
       and matches_time_of_day(m.starts_at, p_time_of_day)
       and matches_format(m.size_per_gender, p_formats)
       and (p_min_host_score is null or coalesce(h.host_score, 0) >= p_min_host_score)
       and (not p_zero_no_shows or not exists (select 1 from seats ns where ns.user_id = h.id and ns.state = 'no_show'))
       and (not p_seats_for_me or (
         select count(*) from seats s
          where s.meetup_id = m.id and s.state = 'confirmed'
            and s.gender = (select gender from me)
       ) < m.size_per_gender)
  )
  select ve.id, ve.name, ve.type, ve.area, ve.partner,
         st_x(ve.geo::geometry), st_y(ve.geo::geometry),
         count(f.id)::int,
         coalesce(array_agg(distinct f.vibe_id) filter (where f.id is not null), '{}'),
         exists (select 1 from favourite_spots fs where fs.user_id = auth.uid() and fs.venue_id = ve.id)
    from venues ve
    left join filtered f on f.venue_id = ve.id
   where ve.active
     and (not p_partner_only or ve.partner)
     and ve.geo::geometry && st_makeenvelope(p_min_lng, p_min_lat, p_max_lng, p_max_lat, 4326)
     and (not p_only_my_spots or exists (select 1 from favourite_spots fs where fs.user_id = auth.uid() and fs.venue_id = ve.id))
   group by ve.id
  having count(f.id) > 0 or p_only_my_spots
$$;

-- Home summary: next confirmed meetup, user record, and followed spots with weekly counts.
create or replace function home_summary()
returns table (
  first_name text,
  home_area text,
  meetups_attended int,
  no_shows int,
  next_meetup_id uuid,
  next_vibe text,
  next_vibe_icon text,
  next_venue_name text,
  next_spot_name text,
  next_starts_at timestamptz,
  next_size_per_gender int,
  next_partner_name text,
  next_partner_age int,
  next_updates_count int
)
language sql stable security definer set search_path = public, extensions as $$
  with me as (select * from profiles where id = auth.uid()),
  nxt as (
    select m.*, v.name v_name, v.icon v_icon, ve.name ve_name, sp.name sp_name
      from seats s
      join meetups m on m.id = s.meetup_id
      join vibes v on v.id = m.vibe_id
      join venues ve on ve.id = m.venue_id
      left join venue_spots sp on sp.id = m.spot_id
     where s.user_id = auth.uid()
       and s.state = 'confirmed'
       and m.status in ('open', 'full')
       and m.starts_at > now() - interval '30 minutes'
     order by m.starts_at asc
     limit 1
  ),
  partner as (
    select mask_name(p.first_name) p_name, age_years(p.dob) p_age
      from nxt n
      join seats s on s.meetup_id = n.id and s.user_id <> auth.uid() and s.state = 'confirmed'
      join profiles p on p.id = s.user_id
     order by (p.gender <> (select gender from me)) desc, s.confirmed_at asc
     limit 1
  )
  select me.first_name,
         me.home_area,
         (select count(*) from checkins ck where ck.user_id = me.id)::int,
         (select count(*) from seats ns where ns.user_id = me.id and ns.state = 'no_show')::int,
         nxt.id,
         nxt.v_name,
         nxt.v_icon,
         nxt.ve_name,
         nxt.sp_name,
         nxt.starts_at,
         nxt.size_per_gender,
         (select p_name from partner),
         (select p_age from partner),
         coalesce((select count(*)::int from meetup_updates mu where mu.meetup_id = nxt.id), 0)
    from me
    left join nxt on true
$$;

create or replace function my_spots_summary()
returns table (
  venue_id int, name text, type text, area text, notify boolean,
  meetups_this_week int, label text
)
language sql stable security definer set search_path = public, extensions as $$
  select ve.id, ve.name, ve.type, ve.area, fs.notify,
         count(m.id)::int,
         case when count(m.id) >= 3 then count(m.id) || ' this week' else 'New' end
    from favourite_spots fs
    join venues ve on ve.id = fs.venue_id
    left join meetups m on m.venue_id = ve.id
         and m.status in ('open', 'full')
         and m.starts_at between now() and now() + interval '7 days'
   where fs.user_id = auth.uid() and ve.active
   group by ve.id, fs.notify
   order by count(m.id) desc, ve.id
$$;

create or replace function spot_meetups(p_venue_id int)
returns table (
  meetup_id uuid, vibe text, vibe_icon text, spot_name text, starts_at timestamptz,
  size_per_gender int, men_confirmed int, women_confirmed int, seat_open_for_me boolean
)
language sql stable security definer set search_path = public, extensions as $$
  with me as (select gender from profiles where id = auth.uid())
  select m.id, v.name, v.icon, sp.name, m.starts_at, m.size_per_gender,
         (select count(*) from seats s where s.meetup_id = m.id and s.state = 'confirmed' and s.gender = 'man')::int,
         (select count(*) from seats s where s.meetup_id = m.id and s.state = 'confirmed' and s.gender = 'woman')::int,
         case (select gender from me)
           when 'man' then (select count(*) from seats s where s.meetup_id = m.id and s.state = 'confirmed' and s.gender = 'man') < m.size_per_gender
           else (select count(*) from seats s where s.meetup_id = m.id and s.state = 'confirmed' and s.gender = 'woman') < m.size_per_gender
         end
    from meetups m
    join vibes v on v.id = m.vibe_id
    left join venue_spots sp on sp.id = m.spot_id
   where m.venue_id = p_venue_id
     and m.status in ('open', 'full')
     and m.starts_at > now()
   order by m.starts_at asc
$$;

grant execute on function
  matches_time_of_day(timestamptz, text),
  matches_format(int, text[]),
  feed_meetups(double precision, double precision, int, int, boolean, int, timestamptz, timestamptz, text, text[], boolean, boolean, numeric, boolean, int, int),
  map_venues(double precision, double precision, double precision, double precision, int, boolean, boolean, timestamptz, timestamptz, text, text[], boolean, numeric, boolean),
  home_summary(),
  my_spots_summary(),
  spot_meetups(int)
to authenticated;

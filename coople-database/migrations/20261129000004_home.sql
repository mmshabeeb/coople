-- Coople: Home screen helpers
set search_path = public, extensions;

-- Vibe tiles on Home: meetups this week near the user, per vibe.
-- Counts under 3 are never shown as numbers ("1 this week" makes the app look empty): label = 'New'.
create or replace function vibe_week_counts(p_lat double precision, p_lng double precision, p_radius_km int default 15)
returns table (vibe_id int, name text, icon text, meetups int, seats_for_me int, label text)
language sql stable security definer set search_path = public, extensions as $$
  with me as (select gender from profiles where id = auth.uid()),
  pt as (select st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography g),
  m as (
    select mt.id, mt.vibe_id, mt.size_per_gender,
           (select count(*) from seats s where s.meetup_id = mt.id and s.state = 'confirmed'
              and s.gender = (select gender from me)) taken
      from meetups mt join venues ve on ve.id = mt.venue_id
     where mt.status in ('open', 'full') and mt.starts_at between now() and now() + interval '7 days'
       and st_dwithin(ve.geo, (select g from pt), p_radius_km * 1000)
  )
  select v.id, v.name, v.icon,
         count(m.id)::int,
         count(m.id) filter (where m.taken < m.size_per_gender)::int,
         case when count(m.id) >= 3 then count(m.id) || ' this week' else 'New' end
    from vibes v left join m on m.vibe_id = v.id
   where v.active
   group by v.id
   order by count(m.id) filter (where m.taken < m.size_per_gender) desc, v.id
$$;

grant execute on function vibe_week_counts(double precision, double precision, int) to authenticated;

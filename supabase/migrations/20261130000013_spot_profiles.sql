-- Returns masked profiles of users connected with a given spot (favourite_spots).
set search_path = public, extensions;

create or replace function spot_profiles(p_venue_id int, p_limit int default 20)
returns table (
  user_id uuid,
  name text,
  age int,
  verified boolean,
  host_score numeric,
  home_area text,
  shared_vibes text[]
)
language plpgsql stable security definer set search_path = public, extensions as $$
declare me uuid := auth.uid();
begin
  return query
  select
    p.id,
    mask_name(p.first_name),
    age_years(p.dob),
    (p.verified_at is not null),
    p.host_score,
    p.home_area,
    array(
      select v.name
      from user_vibes uv
      join vibes v on v.id = uv.vibe_id
      where uv.user_id = p.id
      order by v.name
      limit 3
    )
  from favourite_spots fs
  join profiles p on p.id = fs.user_id
  where fs.venue_id = p_venue_id
    and p.open_to_invites = true
    and (p.banned_until is null or p.banned_until < now())
    and (me is null or p.id <> me)
    and (me is null or not are_kept_apart(me, p.id))
  order by (p.verified_at is not null) desc, p.host_score desc nulls last
  limit p_limit;
end;
$$;

grant execute on function spot_profiles(int, int) to authenticated;

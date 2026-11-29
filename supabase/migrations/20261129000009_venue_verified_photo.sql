-- Coople Phase 5: Return the selfie-verified photo in arrived_members(),
-- plus checked-in member status for Grp_Timer and Pick.
set search_path = public, extensions;

create or replace function arrived_members(p_meetup uuid)
returns table (user_id uuid, name text, age int, gender gender_t, photo_path text, arrived_at timestamptz, met boolean, ble_token text)
language plpgsql stable security definer set search_path = public, extensions as $$
begin
  if not exists (select 1 from arrivals a0 where a0.meetup_id = p_meetup and a0.user_id = auth.uid()) then
    raise exception 'Photos show once you reach the venue' using errcode = 'P0001';
  end if;
  return query
    select p.id, mask_name(p.first_name), age_years(p.dob), p.gender,
           (select ph.storage_path from photos ph where ph.user_id = p.id
             order by ph.selfie_matched desc, ph.position asc limit 1),
           a.arrived_at,
           exists (select 1 from checkins c where c.meetup_id = p_meetup and c.user_id = p.id),
           (select t.token from proximity_tokens t where t.meetup_id = p_meetup and t.user_id = p.id
               and t.kind = 'ble' and t.expires_at > now() order by t.expires_at desc limit 1)
      from arrivals a join profiles p on p.id = a.user_id
     where a.meetup_id = p_meetup and a.user_id <> auth.uid()
     order by a.arrived_at;
end $$;

create or replace function checked_in_members(p_meetup uuid)
returns table (
  user_id uuid, name text, age int, gender gender_t, is_host boolean,
  checked_in boolean, method text, my_decision decision_t
)
language sql stable security definer set search_path = public, extensions as $$
  select p.id, mask_name(p.first_name), age_years(p.dob), s.gender, s.is_host,
         exists (select 1 from checkins c where c.meetup_id = p_meetup and c.user_id = p.id),
         (select mp.method from met_pairs mp where mp.meetup_id = p_meetup and p.id in (mp.user_a, mp.user_b) order by mp.at asc limit 1),
         (select d.choice from decisions d where d.meetup_id = p_meetup and d.from_user = auth.uid() and d.to_user = p.id)
    from seats s
    join profiles p on p.id = s.user_id
   where s.meetup_id = p_meetup
     and s.state in ('confirmed', 'no_show')
     and exists (select 1 from seats me where me.meetup_id = p_meetup and me.user_id = auth.uid() and me.state = 'confirmed')
   order by s.is_host desc, s.confirmed_at
$$;

grant execute on function arrived_members(uuid), checked_in_members(uuid) to authenticated;

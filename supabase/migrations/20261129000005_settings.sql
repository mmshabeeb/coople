-- Coople: configurable settings table (`app_settings`) + launch group cap enforcement.
set search_path = public, extensions;

create table app_settings (
  key        text primary key,
  value      jsonb not null,
  updated_at timestamptz not null default now()
);

alter table app_settings enable row level security;
create policy read_settings on app_settings for select to authenticated using (true);

insert into app_settings (key, value) values
  ('deposit_inr', '99'::jsonb),
  ('group_size_cap', '5'::jsonb),
  ('invite_max_open_per_meetup', '3'::jsonb),
  ('invite_max_per_day', '10'::jsonb),
  ('talk_minutes_one_on_one', '5'::jsonb),
  ('talk_minutes_group', '15'::jsonb)
on conflict (key) do nothing;

create or replace function app_setting_int(p_key text, p_default int) returns int
language sql stable security definer set search_path = public, extensions as $$
  select coalesce((select (value #>> '{}')::int from app_settings where key = p_key), p_default)
$$;

-- Updated create_meetup: checks app_settings group_size_cap and reads talk timer minutes.
create or replace function create_meetup(
  p_vibe_id int, p_venue_id int, p_spot_id int, p_starts_at timestamptz,
  p_size int, p_note text default null, p_approve_each boolean default true,
  p_min_age int default 18, p_max_age int default 60
) returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare
  p profiles := me_profile();
  v vibes; ve venues; new_id uuid; hosting int; local_t time;
  size_cap int := app_setting_int('group_size_cap', 5);
  t_one int := app_setting_int('talk_minutes_one_on_one', 5);
  t_grp int := app_setting_int('talk_minutes_group', 15);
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

  if p_size > size_cap then
    raise exception 'Group size cap is currently %+%', size_cap, size_cap using errcode = 'P0001';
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
          p_min_age, p_max_age, case when p_size = 1 then t_one else t_grp end,
          p_starts_at - interval '3 hours')
  returning id into new_id;

  -- Host takes one seat of their own gender
  insert into seats (meetup_id, user_id, gender, state, is_host, confirmed_at)
  values (new_id, p.id, p.gender, 'confirmed', true, now());

  perform refresh_meetup_status(new_id);
  return new_id;
end $$;

-- Updated send_invite: reads invite limits from app_settings.
create or replace function send_invite(p_meetup uuid, p_user uuid) returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare
  m meetups; reason text; new_id uuid;
  max_open int := app_setting_int('invite_max_open_per_meetup', 3);
  max_day  int := app_setting_int('invite_max_per_day', 10);
begin
  select * into m from meetups where id = p_meetup for update;
  if m.id is null or m.host_id is distinct from auth.uid() then raise exception 'Only the host can invite' using errcode = 'P0001'; end if;
  if m.size_per_gender <> 1 then raise exception 'Invites are for 1+1 meetups' using errcode = 'P0001'; end if;
  if m.status <> 'open' or now() >= m.cutoff_at then raise exception 'This meetup is no longer open' using errcode = 'P0001'; end if;

  reason := invite_block_reason(auth.uid());
  if reason is not null then raise exception '%', reason using errcode = 'P0001'; end if;

  if not exists (select 1 from find_coople(p_meetup, 500) f where f.user_id = p_user and f.already_invited is null) then
    raise exception 'This person is not available for this meetup' using errcode = 'P0001';
  end if;
  if (select count(*) from invites where meetup_id = p_meetup and status = 'pending') >= max_open then
    raise exception 'Up to % open invites at a time. Wait for answers or cancel one', max_open using errcode = 'P0001';
  end if;
  if (select count(*) from invites where host_id = auth.uid() and created_at > now() - interval '1 day') >= max_day then
    raise exception 'Up to % invites a day', max_day using errcode = 'P0001';
  end if;

  insert into invites (meetup_id, host_id, invitee_id, expires_at)
  values (p_meetup, auth.uid(), p_user, m.cutoff_at)
  returning id into new_id;
  return new_id;
end $$;

revoke execute on function app_setting_int(text, int) from public, anon, authenticated;
grant execute on function app_setting_int(text, int) to authenticated, service_role;

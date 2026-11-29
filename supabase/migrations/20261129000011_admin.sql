-- Coople Phase 7: Admin metrics & moderation helpers (service_role / admin portal)

set search_path = public, extensions;

-- ---------------------------------------------------------------------------
-- Admin metrics summary (fill rate, ratio balance, no-show rate, match rate)
-- ---------------------------------------------------------------------------
create or replace function admin_dashboard_metrics()
returns table (
  total_users bigint,
  verified_users bigint,
  pending_kyc_count bigint,
  total_meetups bigint,
  open_or_full_meetups bigint,
  fill_rate_pct numeric,
  men_confirmed_total bigint,
  women_confirmed_total bigint,
  no_show_rate_pct numeric,
  match_rate_pct numeric,
  open_urgent_reports bigint
)
language sql stable security definer set search_path = public, extensions as $$
  select
    (select count(*) from profiles) as total_users,
    (select count(*) from profiles where verified_at is not null) as verified_users,
    (select count(*) from kyc_verifications where status = 'pending') as pending_kyc_count,
    (select count(*) from meetups) as total_meetups,
    (select count(*) from meetups where status in ('open', 'full')) as open_or_full_meetups,
    coalesce(
      round(
        100.0 * (select count(*) from meetups where status in ('full', 'done'))::numeric /
        nullif((select count(*) from meetups where status <> 'cancelled'), 0),
        1
      ),
      0.0
    ) as fill_rate_pct,
    (select count(*) from seats where state = 'confirmed' and gender = 'man') as men_confirmed_total,
    (select count(*) from seats where state = 'confirmed' and gender = 'woman') as women_confirmed_total,
    coalesce(
      round(
        100.0 * (select count(*) from seats where state = 'no_show')::numeric /
        nullif((select count(*) from seats where state in ('confirmed', 'no_show')), 0),
        1
      ),
      0.0
    ) as no_show_rate_pct,
    coalesce(
      round(
        100.0 * (select count(distinct meetup_id) from matches)::numeric /
        nullif((select count(*) from meetups where status = 'done'), 0),
        1
      ),
      0.0
    ) as match_rate_pct,
    (select count(*) from reports where status = 'open' and urgent = true) as open_urgent_reports;
$$;

-- Force-cancel any meetup cleanly and mark all confirmed/approved seats refunded
create or replace function admin_force_cancel_meetup(p_meetup uuid)
returns int
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_seat record;
  v_refunded int := 0;
begin
  update meetups set status = 'cancelled' where id = p_meetup;
  if not found then
    raise exception 'Meetup not found';
  end if;

  for v_seat in
    select id from seats where meetup_id = p_meetup and state in ('approved', 'confirmed', 'waitlisted', 'requested')
  loop
    update seats set state = 'cancelled' where id = v_seat.id;
    update deposits
       set status = 'refunded', updated_at = now()
     where seat_id = v_seat.id and status = 'paid';
    if found then
      v_refunded := v_refunded + 1;
    end if;
  end loop;

  return v_refunded;
end $$;

create or replace function admin_resolve_report(p_report_id uuid, p_action text default 'reviewed', p_pause_days int default 0)
returns void
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_reported uuid;
begin
  select reported_id into v_reported from reports where id = p_report_id;
  if not found then
    raise exception 'Report not found';
  end if;

  update reports set status = p_action where id = p_report_id;

  if p_pause_days > 0 then
    update profiles
       set banned_until = greatest(coalesce(banned_until, now()), now() + make_interval(days => p_pause_days)),
           open_to_invites = false
     where id = v_reported;
  elsif p_action = 'dismissed' then
    update profiles set banned_until = null where id = v_reported;
  end if;
end $$;

grant execute on function
  admin_dashboard_metrics(),
  admin_force_cancel_meetup(uuid),
  admin_resolve_report(uuid, text, int)
to service_role;

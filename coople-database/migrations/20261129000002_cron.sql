-- Scheduled jobs (Supabase: enable pg_cron in Database > Extensions first).
set search_path = public, extensions;

create extension if not exists pg_cron;

-- Every minute: close arrivals 30 min after start (no-shows + start late timers),
-- expire 15-minute deposit offers, and release Connect results.
create or replace function run_minute_jobs() returns void
language plpgsql security definer set search_path = public, extensions as $$
declare r record;
begin
  for r in select id from meetups
            where status in ('open', 'full') and starts_at + interval '30 minutes' <= now() loop
    perform close_arrivals(r.id);
  end loop;

  -- unpaid offers go back to the end of the waitlist; the next person gets a turn
  for r in select id, meetup_id, gender from seats
            where state = 'approved' and offer_expires_at < now() loop
    update seats set state = 'waitlisted', offer_expires_at = null, created_at = now() where id = r.id;
    perform promote_waitlist(r.meetup_id, r.gender);
  end loop;

  -- invites expire at the meetup cut-off
  update invites set status = 'expired', responded_at = now() where status = 'pending' and expires_at < now();

  for r in select id from meetups
            where talk_started_at is not null and talk_started_at > now() - interval '1 day' loop
    perform process_results(r.id);
  end loop;
end $$;

revoke execute on function run_minute_jobs() from public, anon, authenticated;

select cron.schedule('coople-minute-jobs', '* * * * *', $$select public.run_minute_jobs()$$);

-- Scenario tests for the core rules. Run after the migration and seed on a throwaway database.
\set ON_ERROR_STOP 1
set search_path = public, extensions;

create or replace function t_as(p_user uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', coalesce(p_user::text, ''), false);
  perform set_config('request.jwt.claim.role', case when p_user is null then 'service_role' else 'authenticated' end, false);
end $$;

create or replace function t_expect_error(q text, frag text) returns text language plpgsql as $$
begin
  execute q;
  raise exception 'EXPECTED ERROR NOT RAISED: %', q;
exception when others then
  if sqlerrm like 'EXPECTED ERROR NOT RAISED%' then raise; end if;
  if position(frag in sqlerrm) = 0 then raise exception 'Wrong error for %: %', q, sqlerrm; end if;
  return 'ok: ' || sqlerrm;
end $$;

create or replace function t_check(cond boolean, label text) returns text language plpgsql as $$
begin
  if not coalesce(cond, false) then raise exception 'CHECK FAILED: %', label; end if;
  return 'pass: ' || label;
end $$;
grant execute on function t_as(uuid), t_expect_error(text, text), t_check(boolean, text) to authenticated;

-- People
insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-0000000000a1', '+910000000001'),  -- Neha (woman, host)
  ('00000000-0000-0000-0000-0000000000b1', '+910000000002'),  -- Rahul (man)
  ('00000000-0000-0000-0000-0000000000b2', '+910000000003'),  -- Ameen (man)
  ('00000000-0000-0000-0000-0000000000a2', '+910000000004'),  -- Divya (woman)
  ('00000000-0000-0000-0000-0000000000c1', '+910000000005');  -- Unverified (man)

select t_as(null);
insert into profiles (id, first_name, dob, gender, home_area) values
  ('00000000-0000-0000-0000-0000000000a1', 'Neha',  '2001-03-14', 'woman', 'Nadakkavu'),
  ('00000000-0000-0000-0000-0000000000b1', 'Rahul', '1997-05-02', 'man',   'Mavoor Road'),
  ('00000000-0000-0000-0000-0000000000b2', 'Ameen', '2000-01-20', 'man',   'West Hill'),
  ('00000000-0000-0000-0000-0000000000a2', 'Divya', '1999-09-09', 'woman', 'Kallai'),
  ('00000000-0000-0000-0000-0000000000c1', 'Ali',   '1998-02-02', 'man',   'Feroke');
update profiles set verified_at = now() where first_name <> 'Ali';

\echo '--- masking ---'
select t_check(mask_name('Neha') = 'Neh***', 'Neha -> Neh***');
select t_check(mask_name('Ameen') = 'Ame***', 'Ameen -> Ame***');
select t_check(mask_name('Ali') = 'Al***', 'Ali -> Al***');

\echo '--- contact info blocked ---'
select t_as('00000000-0000-0000-0000-0000000000b1');
set role authenticated;
select t_expect_error($q$update profiles set job_title = 'call 98470 12345' where id = auth.uid()$q$, 'Contact details');
select t_expect_error($q$insert into profile_prompts values (auth.uid(), 1, 'dm me @rahul_k')$q$, 'Contact details');
select t_expect_error($q$update profiles set gender = 'woman' where id = auth.uid()$q$, 'locked');
select t_expect_error($q$update profiles set strikes = 0, verified_at = null where id = auth.uid()$q$, 'Verification is set by the system');
select t_check((select count(*) from profiles) = 1, 'RLS: user sees only own profile');
reset role;

\echo '--- create meetup ---'
select t_as('00000000-0000-0000-0000-0000000000c1');
set role authenticated;
select t_expect_error($q$select create_meetup(1, 3, 4, (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '1 day 17 hours') at time zone 'Asia/Kolkata', 1)$q$, 'Verify');
reset role;

select t_as('00000000-0000-0000-0000-0000000000a1');
set role authenticated;
select t_expect_error($q$select create_meetup(1, 1, null, (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '1 day 17 hours') at time zone 'Asia/Kolkata', 1)$q$, 'does not fit');
select t_expect_error($q$select create_meetup(1, 3, 4, (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '1 day 17 hours') at time zone 'Asia/Kolkata', 5)$q$, 'Group size');
select t_expect_error($q$select create_meetup(1, 3, 4, (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '1 day 23 hours 30 minutes') at time zone 'Asia/Kolkata', 1)$q$, 'runs between');
select t_expect_error($q$select create_meetup(1, 3, 4, (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '1 day 17 hours') at time zone 'Asia/Kolkata', 1, 'whatsapp me')$q$, 'Contact details');
select create_meetup(1, 3, 4, (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '1 day 17 hours') at time zone 'Asia/Kolkata', 1, 'Easy chat, filter coffee') as m1 \gset
reset role;
select t_check((select count(*) from seats where meetup_id = :'m1' and is_host and state = 'confirmed' and gender = 'woman') = 1, 'host (woman) takes 1 woman seat');

\echo '--- seats and ratio ---'
select t_as('00000000-0000-0000-0000-0000000000a2'); set role authenticated;
select t_check(request_seat(:'m1') = 'waitlisted', 'Divya: women seats full (host) -> waitlist');
reset role;

select t_as('00000000-0000-0000-0000-0000000000b1'); set role authenticated;
select t_check(request_seat(:'m1') = 'requested', 'Rahul requests man seat');
select t_check(
  (select host_name from feed_meetups(11.2601, 75.7712, 10) where meetup_id = :'m1') = 'Neh***',
  'feed shows masked host name');
select t_check(
  (select seat_open_for_me from feed_meetups(11.2601, 75.7712, 10) where meetup_id = :'m1'),
  'feed says a seat is open for a man');
reset role;
select id as rahul_seat from seats where meetup_id = :'m1' and user_id = '00000000-0000-0000-0000-0000000000b1' \gset

select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;
select t_check(request_seat(:'m1') = 'requested', 'Ameen also requests (not yet full)');
select t_expect_error($q$select host_decide_seat('$q$ || :'rahul_seat' || $q$', true)$q$, 'Only the host');
reset role;
select id as ameen_seat from seats where meetup_id = :'m1' and user_id = '00000000-0000-0000-0000-0000000000b2' \gset

select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
select t_check(host_decide_seat(:'rahul_seat', true) = 'approved', 'host approves Rahul');
select t_check(host_decide_seat(:'ameen_seat', true) = 'approved', 'host approves Ameen');
reset role;

-- payments webhook (service role) confirms both: only one man seat exists
select t_as(null);
select t_check(confirm_seat(:'rahul_seat') = 'confirmed', 'Rahul paid -> confirmed');
select t_check(confirm_seat(:'ameen_seat') = 'waitlisted', 'Ameen paid second -> waitlisted, never over the ratio');
select t_check((select status from meetups where id = :'m1') = 'full', 'meetup is full at 1+1');

\echo '--- cancel and waitlist promotion ---'
select t_as('00000000-0000-0000-0000-0000000000b1'); set role authenticated;
select t_check(cancel_my_seat(:'m1') = 'refund', 'Rahul cancels >12h before: refund, no strike');
reset role;
select t_check((select state from seats where id = :'ameen_seat') = 'approved', 'Ameen promoted from waitlist, 15 min to pay');
select t_as(null);
select t_check(confirm_seat(:'ameen_seat') = 'confirmed', 'Ameen pays -> confirmed');

\echo '--- preset updates ---'
select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;
select send_update(:'m1', 'late_10') as upd1 \gset
select t_expect_error($q$select send_update('$q$ || :'m1' || $q$', 'late_10')$q$, 'moment ago');
select t_expect_error($q$select send_update('$q$ || :'m1' || $q$', 'no_problem')$q$, 'only be sent as a reply');
select t_expect_error($q$select send_update('$q$ || :'m1' || $q$', 'spot_moved')$q$, 'Only the host');
select t_expect_error($q$select send_update('$q$ || :'m1' || $q$', 'im_here')$q$, 'at the venue');
reset role;
select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
select t_expect_error($q$select send_update('$q$ || :'m1' || $q$', 'got_it', '$q$ || :'upd1' || $q$')$q$, 'does not fit');
select t_check(send_update(:'m1', 'no_problem', :'upd1') is not null, 'host replies No problem');
select t_check((select count(*) from meetup_updates_feed(:'m1')) = 2, 'feed shows 2 updates');
select t_check((select sender_name from meetup_updates_feed(:'m1') order by created_at limit 1) = 'Ame***', 'update sender masked');
reset role;
select t_as('00000000-0000-0000-0000-0000000000a2'); set role authenticated;
select t_check((select count(*) from meetup_updates_feed(:'m1')) = 0, 'waitlisted Divya cannot read updates');
reset role;

\echo '--- at the venue ---'
-- move the meetup to start in 10 minutes
update meetups set starts_at = now() + interval '10 minutes' where id = :'m1';

select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
select t_check(record_arrival(:'m1', 11.2700, 75.7712) = false, 'Neha 1 km away: not arrived');
select t_check(record_arrival(:'m1', 11.2605, 75.7713) = true, 'Neha within 150 m: arrived');
select t_check(can_tap_talk(:'m1'), 'Neha can use Tap & Talk');
select issue_proximity_token(:'m1', 'ble') as neha_tok \gset
reset role;

select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;
select t_expect_error($q$select * from arrived_members('$q$ || :'m1' || $q$')$q$, 'reach the venue');
select t_check(record_arrival(:'m1', 11.2602, 75.7711), 'Ameen arrived');
select t_check((select name from arrived_members(:'m1')) = 'Neh***', 'Ameen sees masked Neha in Tap & Talk');
select t_expect_error($q$select tap_met('$q$ || :'m1' || $q$', 'not-a-real-token')$q$, 'Could not confirm');
select t_check(tap_met(:'m1', :'neha_tok') = false, 'Ameen taps + Bluetooth pair, but Neha has not tapped yet');
reset role;

select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
select t_check(tap_met(:'m1') = true, 'Neha taps We have met -> both checked in');
select t_check(not can_tap_talk(:'m1'), 'Tap & Talk off after meeting');
select t_check((select talk_started_at is not null from talk_timer(:'m1')), 'talk timer started');
select t_expect_error($q$select set_decision('$q$ || :'m1' || $q$', '00000000-0000-0000-0000-0000000000b2', 'connect')$q$, 'after the talk timer');
reset role;

-- fast-forward past the 5-minute timer
update meetups set talk_started_at = now() - interval '6 minutes' where id = :'m1';

select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
select set_decision(:'m1', '00000000-0000-0000-0000-0000000000b2', 'connect');
select t_check((select status from my_results(:'m1')) = 'pending', 'Neha: pending until she leaves');
reset role;
select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;
select t_expect_error($q$select set_decision('$q$ || :'m1' || $q$', '00000000-0000-0000-0000-0000000000b2', 'pass')$q$, 'other gender');
reset role;
select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;
select set_decision(:'m1', '00000000-0000-0000-0000-0000000000a1', 'pass');
select set_decision(:'m1', '00000000-0000-0000-0000-0000000000a1', 'connect');  -- changed mind before results
reset role;

select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
select record_leave(:'m1');
select t_check((select status from my_results(:'m1')) = 'pending', 'Neha left, Ameen still at the table -> pending');
select t_check((select count(*) from matches) = 0, 'no match while Ameen is still there');
reset role;

select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;
select record_leave(:'m1');
select t_check((select status from my_results(:'m1')) = 'match', 'Ameen: it is a Coople');
select t_check((select other_first_name from my_results(:'m1')) = 'Neha', 'full first name revealed after match');
select t_check((select coupon_code from my_results(:'m1')) like 'COOP-%', 'shared coupon issued');
select match_id as mid from my_results(:'m1') \gset
insert into messages (match_id, sender_id, body) values (:'mid', auth.uid(), 'Same time next Sunday?');
select t_check((select count(*) from match_profile('00000000-0000-0000-0000-0000000000a1')) = 1, 'match can see full profile');
select t_check((select count(*) from match_profile('00000000-0000-0000-0000-0000000000a2')) = 0, 'non-match cannot');
reset role;

select t_as('00000000-0000-0000-0000-0000000000a2'); set role authenticated;
select t_expect_error($q$insert into messages (match_id, sender_id, body) values ('$q$ || :'mid' || $q$', auth.uid(), 'hi')$q$, 'row-level security');
select t_check((select count(*) from messages) = 0, 'outsider cannot read the chat');
reset role;

\echo '--- no-shows ---'
select t_as('00000000-0000-0000-0000-0000000000b1'); set role authenticated;
select create_meetup(2, 1, 1, (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '1 day 6 hours') at time zone 'Asia/Kolkata', 1) as m2 \gset
reset role;
select t_as('00000000-0000-0000-0000-0000000000a2'); set role authenticated;
select request_seat(:'m2');
reset role;
select id as divya_seat from seats where meetup_id = :'m2' and user_id = '00000000-0000-0000-0000-0000000000a2' \gset
select t_as('00000000-0000-0000-0000-0000000000b1'); set role authenticated;
select host_decide_seat(:'divya_seat', true);
reset role;
select t_as(null);
select confirm_seat(:'divya_seat');
update meetups set starts_at = now() - interval '31 minutes' where id = :'m2';
select close_arrivals(:'m2');
select t_check((select count(*) from seats where meetup_id = :'m2' and state = 'no_show') = 2, 'both absent -> no-show');
select t_check((select strikes from profiles where first_name = 'Divya') = 2, 'no-show = 2 strikes');

\echo 'ALL SCENARIOS PASSED'

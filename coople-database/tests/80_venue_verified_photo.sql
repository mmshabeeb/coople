-- Phase 5 checks: arrived_members returns the selfie-verified photo first.
\set ON_ERROR_STOP 1
set search_path = public, extensions;

select t_as('00000000-0000-0000-0000-0000000000b1'); set role authenticated;
select register_photo('00000000-0000-0000-0000-0000000000b1/1.jpg', 1);
select register_photo('00000000-0000-0000-0000-0000000000b1/2.jpg', 2);

-- Mark slot 2 as selfie_matched (e.g., primary uploaded slot 1 wasn't matched, slot 2 was)
reset role; select t_as(null);
update photos set selfie_matched = false where user_id = '00000000-0000-0000-0000-0000000000b1';
update photos set selfie_matched = true where user_id = '00000000-0000-0000-0000-0000000000b1' and position = 2;

select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
do $$
declare mid uuid; sid uuid;
begin
  -- Meetup starting in 10 minutes (override starts_at after insert for arrival window)
  mid := create_meetup(
    1, 3, 4,
    (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '5 days 17 hours') at time zone 'Asia/Kolkata',
    1
  );
  perform t_as('00000000-0000-0000-0000-0000000000b1');
  perform request_seat(mid);
  perform t_as('00000000-0000-0000-0000-0000000000a1');
  select id into sid from seats where meetup_id = mid and user_id = '00000000-0000-0000-0000-0000000000b1';
  perform host_decide_seat(sid, true);
  reset role; perform t_as(null);
  perform confirm_seat(sid);
  update meetups set starts_at = now() + interval '10 minutes' where id = mid;

  perform t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
  perform t_check(record_arrival(mid, 11.2601, 75.7712), 'Neha arrives at partner cafe');
  perform t_as('00000000-0000-0000-0000-0000000000b1');
  perform t_check(record_arrival(mid, 11.2601, 75.7712), 'Rahul arrives at partner cafe');

  perform t_as('00000000-0000-0000-0000-0000000000a1');
  perform t_check(
    (select photo_path from arrived_members(mid) where user_id = '00000000-0000-0000-0000-0000000000b1')
      = '00000000-0000-0000-0000-0000000000b1/2.jpg',
    'arrived_members returns the selfie_matched photo first'
  );

  perform cancel_meetup(mid);
end $$;

reset role;
\echo 'ALL PHASE 5 VERIFIED PHOTO SCENARIOS PASSED'

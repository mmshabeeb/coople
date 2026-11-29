-- Meetup detail, masked seat roster, and invite quota checks (Phase 3).
\set ON_ERROR_STOP 1
set search_path = public, extensions;

select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
do $$
declare mid uuid; rq seat_state;
begin
  mid := create_meetup(
    1, 3, 4,
    (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '2 days 17 hours') at time zone 'Asia/Kolkata',
    1
  );

  -- As Rahul (man), request a seat; detail shows masked host name and deposit_inr=99
  perform t_as('00000000-0000-0000-0000-0000000000b1');
  rq := request_seat(mid);
  perform t_check(rq = 'requested', '1+1 request starts as requested');
  perform t_check((select host_name from meetup_detail(mid)) = 'Neh***', 'meetup_detail masks host name');
  perform t_check((select deposit_inr from meetup_detail(mid)) = 99, 'meetup_detail reads deposit_inr from app_settings');

  -- Another member (Ameen) must NOT see Rahul's unconfirmed request in meetup_seats_view
  perform t_as('00000000-0000-0000-0000-0000000000b2');
  perform t_check(
    (select count(*) from meetup_seats_view(mid) where state = 'requested') = 0,
    'non-host cannot see pending requests in meetup_seats_view'
  );

  -- Host (Neha) CAN see Rahul's masked request
  perform t_as('00000000-0000-0000-0000-0000000000a1');
  perform t_check(
    (select name from meetup_seats_view(mid) where state = 'requested') = 'Rah***',
    'host sees masked requester name in meetup_seats_view'
  );
  perform t_check(
    (select max_for_meetup from invite_quota_status(mid)) = 3,
    'invite_quota_status reads max_for_meetup from app_settings'
  );

  perform cancel_meetup(mid);
end $$;

reset role;
\echo 'ALL PHASE 3 MEETUP DETAIL SCENARIOS PASSED'

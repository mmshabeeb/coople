-- Discovery filter checks (Phase 2). Run after 10, 20, 30, 40.
\set ON_ERROR_STOP 1
set search_path = public, extensions;

select t_as(null);
update profiles set host_score = 4.9 where id = '00000000-0000-0000-0000-0000000000a1'; -- Neha

-- Create a partner cafe 1+1 coffee meetup (evening) and a beach 3+3 walk (morning)
select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
do $$
declare m_coffee uuid; m_walk uuid;
begin
  m_coffee := create_meetup(
    1, 3, 4,
    (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '2 days 18 hours') at time zone 'Asia/Kolkata',
    1
  );
  m_walk := create_meetup(
    2, 1, 1,
    (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '3 days 6 hours') at time zone 'Asia/Kolkata',
    3
  );

  -- As Rahul (man), seats_for_me=true shows both
  perform t_as('00000000-0000-0000-0000-0000000000b1');
  perform t_check(
    (select count(*) from feed_meetups(11.2601, 75.7712, 15, null, true, 50, null, null, null, array['1+1'], false, true, 4.5, true, null, null) where meetup_id = m_coffee) = 1,
    'partner + 1+1 + host_score 4.5+ filter matches coffee meetup'
  );
  perform t_check(
    (select count(*) from feed_meetups(11.2601, 75.7712, 15, null, true, 50, null, null, 'early_morning', array['small_group'], false, false, null, false, null, null) where meetup_id = m_walk) = 1,
    'early_morning + small_group filter matches morning walk'
  );
  perform t_check(
    (select count(*) from map_venues(75.70, 11.20, 75.85, 11.30, null, false, true, null, null, null, array['1+1'], true, 4.5, true) where venue_id = 3) = 1,
    'map_venues filters by format, partner_only, host_score, and zero_no_shows'
  );
  perform t_check(
    (select count(*) from spot_meetups(3) where meetup_id = m_coffee) = 1,
    'spot_meetups returns upcoming meetup at partner cafe'
  );

  perform t_as('00000000-0000-0000-0000-0000000000a1');
  perform t_check(
    (select next_meetup_id from home_summary()) is not null,
    'home_summary returns next confirmed meetup for host'
  );

  perform cancel_meetup(m_coffee);
  perform cancel_meetup(m_walk);
end $$;

reset role;
\echo 'ALL DISCOVERY FILTER SCENARIOS PASSED'

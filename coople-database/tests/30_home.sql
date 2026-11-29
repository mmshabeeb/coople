-- Home helpers. Run after 10 and 20.
\set ON_ERROR_STOP 1
set search_path = public, extensions;
select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;
select t_check((select label from vibe_week_counts(11.2601, 75.7712) where name = 'Football') = 'New', 'fewer than 3 meetups shows "New", not a number');
select t_check((select count(*) from vibe_week_counts(11.2601, 75.7712)) = 8, 'all 8 vibes listed');
reset role;
select t_as(null);
-- add 3 football meetups this week at the turf
insert into meetups (host_id, vibe_id, venue_id, starts_at, size_per_gender, cutoff_at)
select '00000000-0000-0000-0000-0000000000a2', 3, 4, now() + make_interval(days => g), 3, now() + make_interval(days => g) - interval '3 hours'
  from generate_series(1, 3) g;
select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;
select t_check((select label from vibe_week_counts(11.2601, 75.7712) where name = 'Football') like '% this week', '3 or more shows the real count');
reset role;
\echo 'ALL HOME SCENARIOS PASSED'

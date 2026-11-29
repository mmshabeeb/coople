-- App settings & launch group cap checks. Run after 10, 20, 30.
\set ON_ERROR_STOP 1
set search_path = public, extensions;

select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
select t_check(app_setting_int('deposit_inr', 0) = 99, 'deposit default is 99');
select t_check(app_setting_int('group_size_cap', 0) = 5, 'group size cap default is 5');
select t_check(app_setting_int('invite_max_open_per_meetup', 0) = 3, 'max open invites default is 3');
select t_check(app_setting_int('invite_max_per_day', 0) = 10, 'max daily invites default is 10');
select t_check(app_setting_int('talk_minutes_one_on_one', 0) = 5, '1+1 talk timer default is 5');
select t_check(app_setting_int('talk_minutes_group', 0) = 15, 'group talk timer default is 15');
select t_check((select max(max_size) from vibes) <= 5, 'launch seed caps all vibes at 5+5');

-- Even if a vibe is edited to max_size=7, app_settings group_size_cap=5 blocks creating 6+6.
reset role;
select t_as(null);
update vibes set max_size = 7 where name = 'Football';
select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
select t_expect_error(
  $$select create_meetup(3, 4, 5, (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '2 days 19 hours') at time zone 'Asia/Kolkata', 6)$$,
  'Group size cap is currently 5+5'
);

-- Verify group meetup uses talk_minutes_group from app_settings (15).
do $$
declare mid uuid; tm int;
begin
  mid := create_meetup(3, 4, 5, (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '2 days 19 hours') at time zone 'Asia/Kolkata', 3);
  select talk_minutes into tm from meetups where id = mid;
  perform t_check(tm = 15, 'group meetup gets talk_minutes=15 from app_settings');
  perform cancel_meetup(mid);
end $$;

-- Restore vibe max_size to 5
reset role;
select t_as(null);
update vibes set max_size = 5 where name = 'Football';
\echo 'ALL SETTINGS SCENARIOS PASSED'

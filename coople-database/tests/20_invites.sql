-- Find your Coople + Request box. Run after 10_scenarios.sql on the same database.
\set ON_ERROR_STOP 1
set search_path = public, extensions;

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-0000000000a3', '+910000000006'),  -- Fathima
  ('00000000-0000-0000-0000-0000000000a4', '+910000000007'),  -- Sana
  ('00000000-0000-0000-0000-0000000000a5', '+910000000008'),  -- Riya
  ('00000000-0000-0000-0000-0000000000a6', '+910000000009');  -- Zara
select t_as(null);
insert into profiles (id, first_name, dob, gender, verified_at, open_to_invites) values
  ('00000000-0000-0000-0000-0000000000a3', 'Fathima', '1999-04-04', 'woman', now(), true),
  ('00000000-0000-0000-0000-0000000000a4', 'Sana',    '2000-06-06', 'woman', now(), true),
  ('00000000-0000-0000-0000-0000000000a5', 'Riya',    '1998-08-08', 'woman', now(), true),
  ('00000000-0000-0000-0000-0000000000a6', 'Zara',    '2001-01-01', 'woman', now(), true);
-- Ameen (host) and Neha live on the same street; Divya opts in; everyone likes coffee
update profiles set home_geo = st_setsrid(st_makepoint(75.7800, 11.2500), 4326)::geography where first_name = 'Ameen';
update profiles set home_geo = st_setsrid(st_makepoint(75.7805, 11.2504), 4326)::geography, open_to_invites = true where first_name = 'Neha';
update profiles set open_to_invites = true where first_name = 'Divya';
insert into user_vibes select id, 1 from profiles where first_name in ('Ameen','Neha','Divya','Sana','Riya','Zara');
update profiles set free_times = '{weekday_evening,weekend}' where first_name = 'Sana';

\echo '--- who can invite ---'
select t_as('00000000-0000-0000-0000-0000000000b1'); set role authenticated;   -- Rahul: no-show strikes
select create_meetup(1, 3, 4, (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '2 days 17 hours') at time zone 'Asia/Kolkata', 1) as rm \gset
select t_expect_error($q$select send_invite('$q$ || :'rm' || $q$', '00000000-0000-0000-0000-0000000000a4')$q$, 'no strikes');
reset role;

select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;   -- Ameen: attended a meetup, 0 strikes
select create_meetup(1, 3, 4, (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '2 days 18 hours') at time zone 'Asia/Kolkata', 1) as am \gset
reset role;
select t_as('00000000-0000-0000-0000-0000000000a6'); set role authenticated;
insert into blocks values (auth.uid(), '00000000-0000-0000-0000-0000000000b2');  -- Zara blocks Ameen
reset role;

\echo '--- search ---'
select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;
select t_check((select count(*) from find_coople(:'am') where name = 'Div***') = 1, 'Divya shows (opted in, likes coffee)');
select t_check((select count(*) from find_coople(:'am') where name = 'San***') = 1, 'Sana shows');
select t_check((select count(*) from find_coople(:'am') where name = 'Neh***') = 0, 'Neha hidden: lives within 1 km of the host');
select t_check((select count(*) from find_coople(:'am') where name = 'Zar***') = 0, 'Zara hidden: she blocked the host');
select t_check((select count(*) from find_coople(:'am') where name = 'Fat***') = 0, 'Fathima hidden: no shared vibe or spot');
select t_check((select count(*) from find_coople(:'am') f join profiles p on false) = 0, 'no full names or photos returned');
reset role;
select t_as('00000000-0000-0000-0000-0000000000a3'); set role authenticated;
insert into favourite_spots values (auth.uid(), 3, true);   -- Fathima follows the cafe
reset role;
select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;
select t_check((select count(*) from find_coople(:'am') where name = 'Fat***' and likes_this_spot) = 1, 'Fathima now shows: she follows this spot');

\echo '--- send invites ---'
select t_expect_error($q$select send_invite('$q$ || :'am' || $q$', '00000000-0000-0000-0000-0000000000a1')$q$, 'not available');
select send_invite(:'am', '00000000-0000-0000-0000-0000000000a2') as inv_divya \gset
select send_invite(:'am', '00000000-0000-0000-0000-0000000000a3') as inv_fathima \gset
select send_invite(:'am', '00000000-0000-0000-0000-0000000000a4') as inv_sana \gset
select t_expect_error($q$select send_invite('$q$ || :'am' || $q$', '00000000-0000-0000-0000-0000000000a5')$q$, 'Up to 3 open invites');
select t_expect_error($q$select send_invite('$q$ || :'am' || $q$', '00000000-0000-0000-0000-0000000000a2')$q$, 'not available');
reset role;

\echo '--- request box ---'
select t_as('00000000-0000-0000-0000-0000000000a2'); set role authenticated;   -- Divya
select t_check((select count(*) from request_box() where kind = 'invite_received' and status = 'pending') = 1, 'Divya sees the invite in her request box');
select t_check((select person_name from request_box() where kind = 'invite_received') = 'Ame***', 'host name masked in the invite');
select t_check(respond_invite(:'inv_divya', false) = 'declined', 'Divya declines');
reset role;
select t_as('00000000-0000-0000-0000-0000000000b2'); set role authenticated;
select t_check((select status from request_box() where item_id = :'inv_divya') = 'not_available', 'host only sees "not available"');
select send_invite(:'am', '00000000-0000-0000-0000-0000000000a5') as inv_riya \gset
reset role;

\echo '--- accept = same path as an accepted request ---'
select t_as('00000000-0000-0000-0000-0000000000a3'); set role authenticated;   -- Fathima
select t_check(respond_invite(:'inv_fathima', true) = 'pay_deposit', 'Fathima accepts: 15 minutes to pay');
select t_check((select count(*) from request_box() where kind = 'pay_deposit') = 1, 'deposit step shows in her request box');
reset role;
select id as fat_seat from seats where meetup_id = :'am' and user_id = '00000000-0000-0000-0000-0000000000a3' \gset
select t_as(null);
select t_check(confirm_seat(:'fat_seat') = 'confirmed', 'deposit paid: seat confirmed');
select t_check((select status from meetups where id = :'am') = 'full', 'meetup full, slot closed');
select t_check((select count(*) from invites where meetup_id = :'am' and status = 'pending') = 0, 'other open invites closed automatically');
select t_as('00000000-0000-0000-0000-0000000000a4'); set role authenticated;   -- Sana
select t_expect_error($q$select respond_invite('$q$ || :'inv_sana' || $q$', true)$q$, 'no longer open');
reset role;

\echo 'ALL INVITE SCENARIOS PASSED'

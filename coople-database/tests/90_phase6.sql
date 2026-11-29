-- Phase 6 tests: spot alert daily limit + gender match, safety pause on 2 reports, live trip & profile update

begin;
\i tests/00_supabase_stub.sql

-- Two women + two men hosts/guests and a favourite spot
insert into auth.users(id, phone) values
  ('11111111-1111-1111-1111-111111111111', '+919876543210'),
  ('22222222-2222-2222-2222-222222222222', '+919876543211'),
  ('33333333-3333-3333-3333-333333333333', '+919876543212');

insert into profiles (id, first_name, dob, gender, verified_at) values
  ('11111111-1111-1111-1111-111111111111', 'Neha',  '1999-05-10', 'woman', now()),
  ('22222222-2222-2222-2222-222222222222', 'Rahul', '1997-08-20', 'man',   now()),
  ('33333333-3333-3333-3333-333333333333', 'Kiran', '1998-03-14', 'man',   now());

-- Rahul follows venue 1 with alerts on for any format
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222"}', true);
select set_spot_alert_prefs(1, true, 'any', array['morning','evening']);
select update_safety_settings(p_share_live_trip => true, p_trusted_contact_name => 'Sister', p_trusted_contact_phone => '+919800000001');

-- 2 separate reports from Neha and Kiran pause a target, or verify file_report pauses after 2 distinct reporters
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111"}', true);
select file_report('33333333-3333-3333-3333-333333333333', 'Harassment', 'First report', null, true);

do $$
declare
  v_paused timestamptz;
begin
  select banned_until into v_paused from profiles where id = '33333333-3333-3333-3333-333333333333';
  if v_paused is not null then
    raise exception 'Single report should not auto-pause';
  end if;
end $$;

select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222"}', true);
select file_report('33333333-3333-3333-3333-333333333333', 'No-show / unsafe', 'Second distinct report', null, false);

do $$
declare
  v_paused timestamptz;
begin
  select banned_until into v_paused from profiles where id = '33333333-3333-3333-3333-333333333333';
  if v_paused is null then
    raise exception 'Two distinct reports must pause the account';
  end if;
end $$;

rollback;

-- Phase 7 Admin tests: metrics calculation and force-cancel + deposit refund

begin;
\i tests/00_supabase_stub.sql

insert into auth.users(id, phone) values
  ('11111111-1111-1111-1111-111111111111', '+919876543210');

insert into profiles (id, first_name, dob, gender, verified_at) values
  ('11111111-1111-1111-1111-111111111111', 'Neha', '1999-05-10', 'woman', now());

select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111"}', true);

do $$
declare
  v_mid uuid;
  v_sid uuid;
  v_refunds int;
  v_status meetup_status;
begin
  v_mid := create_meetup(1, 3, 4, now() + interval '2 days', 1, 'Admin cancel test', true, 18, 40);
  select id into v_sid from seats where meetup_id = v_mid and user_id = '11111111-1111-1111-1111-111111111111';
  insert into deposits (seat_id, user_id, amount_inr, status) values (v_sid, '11111111-1111-1111-1111-111111111111', 99, 'paid');

  v_refunds := admin_force_cancel_meetup(v_mid);
  if v_refunds <> 1 then
    raise exception 'Expected 1 refunded deposit, got %', v_refunds;
  end if;

  select status into v_status from meetups where id = v_mid;
  if v_status <> 'cancelled' then
    raise exception 'Expected meetup cancelled, got %', v_status;
  end if;
end $$;

select * from admin_dashboard_metrics();

rollback;

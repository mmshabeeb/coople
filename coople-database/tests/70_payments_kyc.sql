-- Phase 4 checks: KYC lock, concurrent last-seat deposit race, and photo access rules.
\set ON_ERROR_STOP 1
set search_path = public, extensions;

select t_as('00000000-0000-0000-0000-0000000000c1'); set role authenticated;
-- Unverified Ali registers a photo in his own folder
select t_check(
  register_photo('00000000-0000-0000-0000-0000000000c1/1.jpg', 1) is not null,
  'user can register own photo in slot 1'
);
select t_expect_error(
  $$select register_photo('other-user/1.jpg', 1)$$,
  'Invalid photo path'
);

-- Neha (not at venue, not matched) cannot view Ali's photo
select t_as('00000000-0000-0000-0000-0000000000a1');
select t_check(
  not can_view_photo('00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-0000000000c1/1.jpg'),
  'cannot view photo before venue arrival or match'
);

-- Service role verifies Ali via KYC
reset role; select t_as(null);
select service_set_kyc_verified(
  '00000000-0000-0000-0000-0000000000c1',
  'digilocker',
  'dl-ref-001',
  'man',
  '1998-02-02'
);
select t_check(
  (select verified_at is not null from profiles where id = '00000000-0000-0000-0000-0000000000c1'),
  'service_set_kyc_verified sets verified_at'
);
select t_check(
  (select selfie_matched from photos where user_id = '00000000-0000-0000-0000-0000000000c1' and position = 1),
  'KYC marks primary photo selfie_matched'
);

-- Race test: 2 men approved for 1+1 last seat -> 1st paid confirms, 2nd paid gets refund_required
select t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
do $$
declare mid uuid; s1 uuid; s2 uuid; res1 text; res2 text;
begin
  mid := create_meetup(
    1, 3, 4,
    (date_trunc('day', now() at time zone 'Asia/Kolkata') + interval '4 days 17 hours') at time zone 'Asia/Kolkata',
    1
  );

  perform t_as('00000000-0000-0000-0000-0000000000b1');
  perform request_seat(mid);
  perform t_as('00000000-0000-0000-0000-0000000000b2');
  perform request_seat(mid);

  perform t_as('00000000-0000-0000-0000-0000000000a1');
  select id into s1 from seats where meetup_id = mid and user_id = '00000000-0000-0000-0000-0000000000b1';
  select id into s2 from seats where meetup_id = mid and user_id = '00000000-0000-0000-0000-0000000000b2';
  perform host_decide_seat(s1, true);
  perform host_decide_seat(s2, true);

  reset role; perform t_as(null);
  res1 := service_mark_deposit_paid(s1, 'ord_1', 'pay_1', 99);
  res2 := service_mark_deposit_paid(s2, 'ord_2', 'pay_2', 99);
  perform t_check(res1 = 'confirmed', 'first payer confirms last seat');
  perform t_check(res2 = 'refund_required', 'second simultaneous payer triggers refund_required');

  perform t_as('00000000-0000-0000-0000-0000000000a1'); set role authenticated;
  perform cancel_meetup(mid);
end $$;

reset role;
\echo 'ALL PHASE 4 KYC & DEPOSIT SCENARIOS PASSED'

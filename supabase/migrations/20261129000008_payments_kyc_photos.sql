-- Coople Phase 4: KYC verification, Razorpay deposits/refunds, and private photo access.
set search_path = public, extensions;

create table deposits (
  id                  uuid primary key default gen_random_uuid(),
  seat_id             uuid not null unique references seats(id) on delete cascade,
  user_id             uuid not null references profiles(id),
  meetup_id           uuid not null references meetups(id) on delete cascade,
  amount_inr          int not null check (amount_inr > 0),
  razorpay_order_id   text unique,
  razorpay_payment_id text unique,
  status              text not null default 'created'
                      check (status in ('created', 'paid', 'refund_pending', 'refunded', 'forfeited')),
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);
alter table deposits enable row level security;
create policy own_deposits on deposits for select to authenticated using (user_id = auth.uid());

create table kyc_verifications (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references profiles(id) on delete cascade,
  vendor      text not null,
  vendor_ref  text,
  status      text not null default 'pending' check (status in ('pending', 'verified', 'rejected')),
  reason      text,
  created_at  timestamptz not null default now(),
  verified_at timestamptz
);
alter table kyc_verifications enable row level security;
create policy own_kyc on kyc_verifications for select to authenticated using (user_id = auth.uid());

-- Register an uploaded photo in the private `photos` bucket (max 6 per user).
create or replace function register_photo(p_storage_path text, p_position int) returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare pid uuid;
begin
  if p_position < 1 or p_position > 6 then
    raise exception 'Photo slot must be between 1 and 6' using errcode = 'P0001';
  end if;
  if p_storage_path is null or left(p_storage_path, 37) <> auth.uid()::text || '/' then
    raise exception 'Invalid photo path' using errcode = 'P0001';
  end if;
  insert into photos (user_id, storage_path, position)
  values (auth.uid(), p_storage_path, p_position)
  on conflict (user_id, position) do update
     set storage_path = excluded.storage_path, selfie_matched = false
  returning id into pid;
  return pid;
end $$;

-- Authorizes the `photo-url` edge function before signing a private Storage link.
-- Never returns photos before arrival at the venue (150 m) or outside a mutual Connect.
create or replace function can_view_photo(p_target_user uuid, p_storage_path text) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select p_target_user = auth.uid()
      or exists (
        select 1 from matches m
         where (m.user_a = auth.uid() and m.user_b = p_target_user)
            or (m.user_b = auth.uid() and m.user_a = p_target_user)
      )
      or exists (
        select 1
          from arrivals a_me
          join arrivals a_them on a_them.meetup_id = a_me.meetup_id
          join photos ph on ph.user_id = p_target_user and ph.storage_path = p_storage_path
         where a_me.user_id = auth.uid()
           and a_them.user_id = p_target_user
           and a_me.left_at is null
           and ph.id = (
             select p2.id from photos p2
              where p2.user_id = p_target_user
              order by p2.selfie_matched desc, p2.position asc
              limit 1
           )
      )
$$;

-- Service role only: called by `kyc-verify` edge function after vendor confirmation.
create or replace function service_set_kyc_verified(
  p_user uuid, p_vendor text, p_vendor_ref text, p_gender gender_t, p_dob date
) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if p_dob > current_date - interval '18 years' then
    raise exception 'Must be 18 or older' using errcode = 'P0001';
  end if;

  insert into kyc_verifications (user_id, vendor, vendor_ref, status, verified_at)
  values (p_user, p_vendor, p_vendor_ref, 'verified', now());

  update profiles
     set verified_at = coalesce(verified_at, now()),
         gender = p_gender,
         dob = p_dob
   where id = p_user;

  update photos
     set selfie_matched = true
   where id = (select id from photos where user_id = p_user order by position asc limit 1);
end $$;

-- Service role only: called by `razorpay-webhook` after signature verification.
-- Confirms the seat under row lock; if the last seat was already taken, marks refund_pending.
create or replace function service_mark_deposit_paid(
  p_seat uuid, p_order_id text, p_payment_id text, p_amount_inr int
) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare s seats; result seat_state;
begin
  select * into s from seats where id = p_seat;
  if s.id is null then raise exception 'Seat not found' using errcode = 'P0001'; end if;

  result := confirm_seat(p_seat);

  insert into deposits (seat_id, user_id, meetup_id, amount_inr, razorpay_order_id, razorpay_payment_id, status)
  values (
    s.id, s.user_id, s.meetup_id, p_amount_inr, p_order_id, p_payment_id,
    case when result = 'confirmed' then 'paid' else 'refund_pending' end
  )
  on conflict (seat_id) do update
     set razorpay_order_id = excluded.razorpay_order_id,
         razorpay_payment_id = excluded.razorpay_payment_id,
         status = excluded.status,
         updated_at = now();

  return case when result = 'confirmed' then 'confirmed' else 'refund_required' end;
end $$;

create or replace function service_mark_deposit_refunded(p_seat uuid) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  update deposits set status = 'refunded', updated_at = now() where seat_id = p_seat;
end $$;

revoke execute on function
  register_photo(text, int),
  can_view_photo(uuid, text),
  service_set_kyc_verified(uuid, text, text, gender_t, date),
  service_mark_deposit_paid(uuid, text, text, int),
  service_mark_deposit_refunded(uuid)
from public, anon, authenticated;

grant execute on function register_photo(text, int), can_view_photo(uuid, text) to authenticated;
grant execute on function
  service_set_kyc_verified(uuid, text, text, gender_t, date),
  service_mark_deposit_paid(uuid, text, text, int),
  service_mark_deposit_refunded(uuid)
to service_role;

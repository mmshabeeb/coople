-- In-app selfie verification submission & status lookup.
set search_path = public, extensions;

create or replace function submit_selfie_verification(p_storage_path text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'Not signed in' using errcode = 'P0001';
  end if;
  if p_storage_path is null or left(p_storage_path, 37) <> uid::text || '/' then
    raise exception 'Invalid photo path' using errcode = 'P0001';
  end if;

  insert into photos (user_id, storage_path, position, selfie_matched)
  values (uid, p_storage_path, 1, true)
  on conflict (user_id, position) do update
     set storage_path = excluded.storage_path,
         selfie_matched = true;

  insert into kyc_verifications (user_id, vendor, vendor_ref, status)
  values (uid, 'in_app_selfie', p_storage_path, 'pending');

  return 'pending';
end;
$$;

create or replace function my_latest_kyc_status() returns text
language sql stable security definer set search_path = public, extensions as $$
  select case
    when exists (select 1 from profiles p where p.id = auth.uid() and p.verified_at is not null)
      then 'verified'
    else (
      select k.status
      from kyc_verifications k
      where k.user_id = auth.uid()
      order by k.created_at desc
      limit 1
    )
  end;
$$;

grant execute on function submit_selfie_verification(text) to authenticated;
grant execute on function my_latest_kyc_status() to authenticated;

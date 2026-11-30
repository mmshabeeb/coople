-- Store 4 selfie verification image paths in kyc_verifications (never in `photos` table)
-- and auto-delete verification images from `coople_storage` after 30 days.
set search_path = public, extensions;

create or replace function submit_selfie_verification(
  p_storage_path text default null,
  p_video_path text default null,
  p_challenges text[] default '{}',
  p_image_paths text[] default null
) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare
  uid uuid := auth.uid();
  paths text[];
begin
  if uid is null then
    raise exception 'Not signed in' using errcode = 'P0001';
  end if;

  if p_image_paths is not null and array_length(p_image_paths, 1) > 0 then
    paths := p_image_paths;
  elsif p_storage_path is not null then
    paths := array[p_storage_path];
  else
    paths := '{}'::text[];
  end if;

  insert into kyc_verifications (user_id, vendor, vendor_ref, reason, status)
  values (
    uid,
    'in_app_selfie',
    to_jsonb(paths)::text,
    case when array_length(p_challenges, 1) > 0 then array_to_string(p_challenges, ', ') else null end,
    'pending'
  );

  return 'pending';
end;
$$;

grant execute on function submit_selfie_verification(text, text, text[], text[]) to authenticated;

create or replace function cleanup_expired_selfie_verifications() returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  delete from storage.objects
   where bucket_id = 'coople_storage'
     and name like '%/selfie_verify/%'
     and created_at < now() - interval '30 days';

  update kyc_verifications
     set vendor_ref = null
   where vendor = 'in_app_selfie'
     and created_at < now() - interval '30 days'
     and vendor_ref is not null;
end;
$$;

revoke execute on function cleanup_expired_selfie_verifications() from public, anon, authenticated;

select cron.schedule(
  'coople-cleanup-selfie-30d',
  '0 3 * * *',
  $$select public.cleanup_expired_selfie_verifications()$$
);

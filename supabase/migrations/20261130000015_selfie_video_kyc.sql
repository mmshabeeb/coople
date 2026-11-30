-- Allow selfie verification video uploads in `photos` bucket and store video path + challenges in kyc_verifications.
set search_path = public, extensions;

update storage.buckets
   set allowed_mime_types = null,
       file_size_limit = 52428800
 where id = 'photos';

create or replace function submit_selfie_verification(
  p_storage_path text,
  p_video_path text default null,
  p_challenges text[] default '{}'
) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'Not signed in' using errcode = 'P0001';
  end if;

  if p_storage_path is not null and left(p_storage_path, 37) = uid::text || '/' then
    insert into photos (user_id, storage_path, position, selfie_matched)
    values (uid, p_storage_path, 1, true)
    on conflict (user_id, position) do update
       set storage_path = excluded.storage_path,
           selfie_matched = true;
  end if;

  insert into kyc_verifications (user_id, vendor, vendor_ref, reason, status)
  values (
    uid,
    'in_app_selfie',
    coalesce(p_video_path, p_storage_path),
    case when array_length(p_challenges, 1) > 0 then array_to_string(p_challenges, ', ') else null end,
    'pending'
  );

  return 'pending';
end;
$$;

grant execute on function submit_selfie_verification(text, text, text[]) to authenticated;

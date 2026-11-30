-- Storage RLS policies for `coople_storage` bucket so authenticated users can upload/read their own images.
set search_path = public, extensions;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'coople_storage_own_select'
  ) then
    create policy coople_storage_own_select on storage.objects
      for select to authenticated
      using (bucket_id = 'coople_storage' and (storage.foldername(name))[1] = auth.uid()::text);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'coople_storage_own_insert'
  ) then
    create policy coople_storage_own_insert on storage.objects
      for insert to authenticated
      with check (bucket_id = 'coople_storage' and (storage.foldername(name))[1] = auth.uid()::text);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'coople_storage_own_update'
  ) then
    create policy coople_storage_own_update on storage.objects
      for update to authenticated
      using (bucket_id = 'coople_storage' and (storage.foldername(name))[1] = auth.uid()::text)
      with check (bucket_id = 'coople_storage' and (storage.foldername(name))[1] = auth.uid()::text);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'coople_storage_own_delete'
  ) then
    create policy coople_storage_own_delete on storage.objects
      for delete to authenticated
      using (bucket_id = 'coople_storage' and (storage.foldername(name))[1] = auth.uid()::text);
  end if;
end $$;

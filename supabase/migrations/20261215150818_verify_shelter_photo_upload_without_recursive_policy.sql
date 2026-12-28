create function app_private.shelter_photo_upload_exists(p_shelter_id uuid, p_object_key text)
returns boolean
language sql stable security definer
set search_path = ''
as $$
    select exists (
        select 1
        from public.shelters s
        join storage.objects o on o.bucket_id = 'shelter-photos' and o.name = p_object_key
        where s.id = p_shelter_id
          and s.representative_id = (select auth.uid())
          and split_part(o.name, '/', 1) = s.id::text
    );
$$;

revoke execute on function app_private.shelter_photo_upload_exists(uuid, text) from public, anon, authenticated;
grant execute on function app_private.shelter_photo_upload_exists(uuid, text) to authenticated;

alter policy shelter_photos_insert_own on public.shelter_photos
    with check (app_private.shelter_photo_upload_exists(shelter_id, object_key));

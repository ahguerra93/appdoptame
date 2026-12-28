create table public.shelter_photos (
    id uuid primary key default gen_random_uuid(),
    shelter_id uuid not null references public.shelters (id) on delete cascade,
    provider text not null,
    bucket text not null,
    object_key text not null,
    sort_order integer not null check (sort_order between 0 and 4),
    unique (shelter_id, sort_order) deferrable initially immediate,
    unique (provider, bucket, object_key),
    constraint shelter_photos_object_reference check (
        provider = 'supabase' and bucket = 'shelter-photos'
        and object_key = shelter_id::text || '/' || split_part(object_key, '/', 2)
        and split_part(object_key, '/', 2) not in ('', '.', '..')
    )
);

alter table public.shelter_photos enable row level security;
revoke all on public.shelter_photos from public, anon, authenticated;
grant select, insert (shelter_id, provider, bucket, object_key, sort_order),
    update (sort_order), delete on public.shelter_photos to authenticated;
grant select, insert, update, delete on public.shelter_photos to service_role;

create policy shelter_photos_read_visible_shelter on public.shelter_photos
    for select to authenticated using (
        app_private.shelter_is_approved(shelter_id)
        or (select app_private.is_admin())
        or exists (
            select 1 from public.shelters s
            where s.id = shelter_id and s.representative_id = (select auth.uid())
        )
    );

create policy shelter_photos_insert_own on public.shelter_photos
    for insert to authenticated with check (
        exists (
            select 1 from public.shelters s
            where s.id = shelter_id and s.representative_id = (select auth.uid())
        )
        and exists (
            select 1 from storage.objects o
            where o.bucket_id = 'shelter-photos' and o.name = object_key
        )
    );

create policy shelter_photos_update_own on public.shelter_photos
    for update to authenticated using (
        exists (
            select 1 from public.shelters s
            where s.id = shelter_id and s.representative_id = (select auth.uid())
        )
    );

create policy shelter_photos_delete_own on public.shelter_photos
    for delete to authenticated using (
        exists (
            select 1 from public.shelters s
            where s.id = shelter_id and s.representative_id = (select auth.uid())
        )
    );

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('shelter-photos', 'shelter-photos', false, 10485760, array['image/jpeg', 'image/png', 'image/webp']);

create policy shelter_objects_read_visible_photo on storage.objects
    for select to authenticated using (
        bucket_id = 'shelter-photos' and (
            exists (
                select 1 from public.shelter_photos photo
                where photo.provider = 'supabase' and photo.bucket = objects.bucket_id
                  and photo.object_key = objects.name
            )
            or exists (
                select 1 from public.shelters s
                where s.id::text = (storage.foldername(objects.name))[1]
                  and s.representative_id = (select auth.uid())
            )
        )
    );

create policy shelter_objects_upload_own on storage.objects
    for insert to authenticated with check (
        bucket_id = 'shelter-photos' and cardinality(storage.foldername(objects.name)) = 1
        and exists (
            select 1 from public.shelters s
            where s.id::text = (storage.foldername(objects.name))[1]
              and s.representative_id = (select auth.uid())
        )
    );

create policy shelter_objects_delete_unregistered_own on storage.objects
    for delete to authenticated using (
        bucket_id = 'shelter-photos'
        and exists (
            select 1 from public.shelters s
            where s.id::text = (storage.foldername(objects.name))[1]
              and s.representative_id = (select auth.uid())
        )
        and not exists (
            select 1 from public.shelter_photos photo
            where photo.provider = 'supabase' and photo.bucket = objects.bucket_id
              and photo.object_key = objects.name
        )
    );

create function app_private.shelter_has_photo(p_shelter_id uuid)
returns boolean
language sql stable security invoker
set search_path = ''
as $$
    select exists (
        select 1 from public.shelter_photos photo
        join storage.objects o on o.bucket_id = photo.bucket and o.name = photo.object_key
        where photo.shelter_id = p_shelter_id and photo.provider = 'supabase'
    );
$$;

revoke execute on function app_private.shelter_has_photo(uuid) from public, anon, authenticated;
grant execute on function app_private.shelter_has_photo(uuid) to authenticated;

create or replace function app_private.review_shelter(p_shelter_id uuid, p_approved boolean, p_rejection_reason text)
returns public.shelters
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_admin();
    shelter public.shelters;
    decision public.shelter_status;
begin
    if p_approved is null or (not p_approved and nullif(btrim(p_rejection_reason), '') is null) then
        raise exception 'A decision and a reason for rejection are required' using errcode = '22023';
    end if;
    decision := case when p_approved then 'approved' else 'rejected' end;
    select * into shelter from public.shelters where id = p_shelter_id for update;
    if not found then
        raise exception 'Shelter unavailable' using errcode = '22023';
    end if;
    if shelter.status = decision then
        return shelter;
    end if;
    if shelter.status <> 'pending' then
        raise exception 'Only pending shelters can be reviewed' using errcode = '22023';
    end if;
    if p_approved and not exists (
        select 1 from public.identity_verifications
        where shelter_id = shelter.id and profile_id = shelter.representative_id and status = 'approved'
    ) then
        raise exception 'Identity must be approved for this shelter registration' using errcode = '22023';
    end if;
    if p_approved and not app_private.shelter_has_photo(shelter.id) then
        raise exception 'At least one shelter photo is required for approval' using errcode = '22023';
    end if;
    update public.shelters set status = decision, reviewed_by = actor,
        reviewed_at = clock_timestamp(),
        rejection_reason = case when p_approved then null else btrim(p_rejection_reason) end
    where id = shelter.id returning * into shelter;
    insert into public.notifications (profile_id, event_type, data)
    values (shelter.representative_id, 'shelter_reviewed', jsonb_build_object('shelter_id', shelter.id, 'status', decision));
    return shelter;
end;
$$;

create or replace function public.shelter_registration_readiness(p_shelter_id uuid default null)
returns jsonb
language sql stable security invoker
set search_path = ''
as $$
    with registration as (
        select id, representative_id, status, name, contact_email, phone, address, city
        from public.shelters
        where representative_id = (select auth.uid())
          and (p_shelter_id is null or id = p_shelter_id)
        order by (status = 'pending') desc, created_at desc, id desc
        limit 1
    ), steps as (
        select
            exists (
                select 1 from public.profiles
                where id = (select auth.uid())
                  and nullif(btrim(first_name), '') is not null
                  and nullif(btrim(first_surname), '') is not null
                  and phone is not null
                  and birth_date is not null
                  and nullif(btrim(address), '') is not null
                  and ((nullif(btrim(city), '') is null) = (department is null))
            ) as profile_completed,
            exists (
                select 1 from public.identity_verifications v
                join registration r on v.shelter_id = r.id and v.profile_id = r.representative_id
                where v.status = 'approved'
            ) as identity_verified,
            exists (
                select 1 from registration
                where nullif(btrim(name), '') is not null
                  and nullif(btrim(contact_email), '') is not null
                  and nullif(btrim(phone), '') is not null
                  and nullif(btrim(address), '') is not null
                  and nullif(btrim(city), '') is not null
            ) as shelter_data_completed,
            exists (select 1 from registration r where app_private.shelter_has_photo(r.id))
                as shelter_photos_completed,
            exists (select 1 from registration where status = 'pending') as registration_pending
    )
    select jsonb_build_object(
        'shelter_id', (select id from registration),
        'shelter_status', (select status from registration),
        'profile_completed', profile_completed,
        'identity_verified', identity_verified,
        'shelter_data_completed', shelter_data_completed,
        'shelter_photos_completed', shelter_photos_completed,
        'ready_for_review', profile_completed and identity_verified and shelter_data_completed
            and shelter_photos_completed and registration_pending
    )
    from steps;
$$;

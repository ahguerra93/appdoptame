create schema app_private;
revoke all on schema app_private from public, anon, authenticated;
grant usage on schema app_private to authenticated, service_role;

create table app_private.admin_accounts (
    user_id uuid primary key references auth.users (id) on delete cascade
);

alter table app_private.admin_accounts enable row level security;
revoke all on app_private.admin_accounts from public, anon, authenticated;
grant select, insert, delete on app_private.admin_accounts to service_role;

create function app_private.is_admin()
returns boolean
language sql stable security definer
set search_path = ''
as $$
    select exists (
        select 1 from app_private.admin_accounts
        where user_id = (select auth.uid())
    );
$$;

create function app_private.shelter_is_approved(shelter uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
    select exists (
        select 1 from public.shelters
        where id = shelter and status = 'approved'
    );
$$;

create function app_private.manages_shelter(shelter uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
    select exists (
        select 1 from public.shelters
        where id = shelter and status = 'approved'
          and representative_id = (select auth.uid())
    );
$$;

-- The private function checks shelter ownership before reading the applicant profile.
create function app_private.shelter_adoption_requests(shelter uuid)
returns table (
    request_id uuid,
    pet_id uuid,
    status public.adoption_status,
    created_at timestamptz,
    review_due_at timestamptz,
    applicant_first_name text,
    applicant_first_surname text,
    applicant_second_surname text,
    applicant_phone text,
    applicant_city text
)
language sql stable security definer
set search_path = ''
as $$
    select request.id, request.pet_id, request.status, request.created_at,
        request.review_due_at, profile.first_name, profile.first_surname,
        profile.second_surname, profile.phone, profile.city
    from public.adoption_requests request
    join public.pets pet on pet.id = request.pet_id
    join public.profiles profile on profile.id = request.applicant_id
    join public.identity_verifications verification on verification.id = request.verification_id
        and verification.profile_id = request.applicant_id
    where pet.shelter_id = shelter
      and (select app_private.manages_shelter(shelter))
      and request.status <> 'awaiting_verification'
      and verification.status = 'approved';
$$;

revoke execute on all functions in schema app_private from public, anon, authenticated;
grant execute on function app_private.is_admin(), app_private.shelter_is_approved(uuid),
    app_private.manages_shelter(uuid), app_private.shelter_adoption_requests(uuid) to authenticated;

create function public.shelter_adoption_requests(shelter uuid)
returns table (
    request_id uuid,
    pet_id uuid,
    status public.adoption_status,
    created_at timestamptz,
    review_due_at timestamptz,
    applicant_first_name text,
    applicant_first_surname text,
    applicant_second_surname text,
    applicant_phone text,
    applicant_city text
)
language sql stable security invoker
set search_path = ''
as $$
    select * from app_private.shelter_adoption_requests(shelter);
$$;

revoke execute on function public.shelter_adoption_requests(uuid) from public, anon, authenticated;
grant execute on function public.shelter_adoption_requests(uuid) to authenticated;

grant select on public.profiles to authenticated;
grant insert (id, first_name, first_surname, second_surname, phone, birth_date, address, city,
    postal_code, avatar_provider, avatar_bucket, avatar_object_key),
    update (first_name, first_surname, second_surname, phone, birth_date, address, city,
    postal_code, avatar_provider, avatar_bucket, avatar_object_key)
    on public.profiles to authenticated;

create policy profiles_read_own on public.profiles
    for select to authenticated using (id = (select auth.uid()));
create policy profiles_insert_own on public.profiles
    for insert to authenticated with check (
        id = (select auth.uid()) and (
            avatar_object_key is null or (
                avatar_provider = 'supabase' and avatar_bucket = 'avatars'
                and split_part(avatar_object_key, '/', 1) = (select auth.uid())::text
            )
        )
    );
create policy profiles_update_own on public.profiles
    for update to authenticated using (id = (select auth.uid()))
    with check (
        id = (select auth.uid()) and (
            avatar_object_key is null or (
                avatar_provider = 'supabase' and avatar_bucket = 'avatars'
                and split_part(avatar_object_key, '/', 1) = (select auth.uid())::text
            )
        )
    );

grant select on public.shelters to authenticated;
grant insert (representative_id, name, contact_email, phone, address, city, postal_code),
    update (name, contact_email, phone, address, city, postal_code)
    on public.shelters to authenticated;

create policy shelters_read_representative_or_admin on public.shelters
    for select to authenticated using (
        representative_id = (select auth.uid()) or (select app_private.is_admin())
    );
create policy shelters_insert_own on public.shelters
    for insert to authenticated with check (representative_id = (select auth.uid()));
create policy shelters_update_own on public.shelters
    for update to authenticated using (representative_id = (select auth.uid()))
    with check (representative_id = (select auth.uid()));

grant select on public.pets, public.pet_photos to authenticated;
grant insert (shelter_id, name, description, age_group, sex, size, housing, temperament,
    energy, good_with_children, good_with_other_pets, sterilized, vaccinations_up_to_date, dewormed),
    update (name, description, age_group, sex, size, housing, temperament, energy,
    good_with_children, good_with_other_pets, sterilized, vaccinations_up_to_date, dewormed)
    on public.pets to authenticated;

create policy pets_read_catalog_or_managed on public.pets
    for select to authenticated using (
        (listing_status = 'listed' and app_private.shelter_is_approved(shelter_id))
        or app_private.manages_shelter(shelter_id)
    );
create policy pets_insert_managed on public.pets
    for insert to authenticated with check (app_private.manages_shelter(shelter_id));
create policy pets_update_managed on public.pets
    for update to authenticated using (app_private.manages_shelter(shelter_id))
    with check (app_private.manages_shelter(shelter_id));

grant insert (pet_id, provider, bucket, object_key, sort_order), update (sort_order), delete
    on public.pet_photos to authenticated;
create policy pet_photos_read_visible_pet on public.pet_photos
    for select to authenticated using (exists (
        select 1 from public.pets where id = pet_id
    ));
create policy pet_photos_insert_managed on public.pet_photos
    for insert to authenticated with check (
        provider = 'supabase' and bucket = 'pet-photos'
        and split_part(object_key, '/', 1) = pet_id::text
        and exists (
            select 1 from public.pets where id = pet_id and app_private.manages_shelter(shelter_id)
        )
    );
create policy pet_photos_update_managed on public.pet_photos
    for update to authenticated using (exists (
        select 1 from public.pets where id = pet_id and app_private.manages_shelter(shelter_id)
    ));
create policy pet_photos_delete_managed on public.pet_photos
    for delete to authenticated using (exists (
        select 1 from public.pets where id = pet_id and app_private.manages_shelter(shelter_id)
    ));

grant select, insert (profile_id, pet_id), delete on public.favorites to authenticated;
create policy favorites_read_own on public.favorites
    for select to authenticated using (profile_id = (select auth.uid()));
create policy favorites_insert_own on public.favorites
    for insert to authenticated with check (
        profile_id = (select auth.uid())
        and exists (select 1 from public.pets where id = pet_id and listing_status = 'listed')
    );
create policy favorites_delete_own on public.favorites
    for delete to authenticated using (profile_id = (select auth.uid()));

grant select, insert (profile_id) on public.identity_verifications to authenticated;
create policy identity_verifications_read_owner_or_admin on public.identity_verifications
    for select to authenticated using (
        profile_id = (select auth.uid()) or (status <> 'draft' and (select app_private.is_admin()))
    );
create policy identity_verifications_insert_own on public.identity_verifications
    for insert to authenticated with check (profile_id = (select auth.uid()));

grant select, insert (verification_id, document_type, provider, bucket, object_key), delete
    on public.identity_documents to authenticated;
create policy identity_documents_read_visible_attempt on public.identity_documents
    for select to authenticated using (exists (
        select 1 from public.identity_verifications where id = verification_id
    ));
create policy identity_documents_insert_own_draft on public.identity_documents
    for insert to authenticated with check (
        provider = 'supabase' and bucket = 'identity-documents'
        and split_part(object_key, '/', 1) = (select auth.uid())::text
        and split_part(object_key, '/', 2) = verification_id::text
        and exists (
            select 1 from public.identity_verifications
            where id = verification_id and profile_id = (select auth.uid()) and status = 'draft'
        )
    );
create policy identity_documents_delete_own_draft on public.identity_documents
    for delete to authenticated using (exists (
        select 1 from public.identity_verifications
        where id = verification_id and profile_id = (select auth.uid()) and status = 'draft'
    ));

grant select on public.adoption_requests, public.adoption_status_history to authenticated;
create policy adoption_requests_read_own on public.adoption_requests
    for select to authenticated using (applicant_id = (select auth.uid()));
create policy adoption_history_read_own on public.adoption_status_history
    for select to authenticated using (exists (
        select 1 from public.adoption_requests where id = request_id
    ));

grant select, update (read_at) on public.notifications to authenticated;
create policy notifications_read_own on public.notifications
    for select to authenticated using (profile_id = (select auth.uid()));
create policy notifications_update_own on public.notifications
    for update to authenticated using (profile_id = (select auth.uid()))
    with check (profile_id = (select auth.uid()));

-- The upload paths are user-id/file, pet-id/file, and user-id/verification-id/file.
-- All three buckets use authenticated downloads or signed URLs.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
    ('avatars', 'avatars', false, 5242880, array['image/jpeg', 'image/png', 'image/webp']),
    ('pet-photos', 'pet-photos', false, 10485760, array['image/jpeg', 'image/png', 'image/webp']),
    ('identity-documents', 'identity-documents', false, 10485760, array['image/jpeg', 'image/png', 'image/webp']);

create policy avatars_read_own on storage.objects for select to authenticated
    using (bucket_id = 'avatars' and (storage.foldername(objects.name))[1] = (select auth.uid())::text);
create policy avatars_upload_own on storage.objects for insert to authenticated
    with check (
        bucket_id = 'avatars' and cardinality(storage.foldername(objects.name)) = 1
        and (storage.foldername(objects.name))[1] = (select auth.uid())::text
    );
create policy avatars_delete_own on storage.objects for delete to authenticated
    using (bucket_id = 'avatars' and (storage.foldername(objects.name))[1] = (select auth.uid())::text);

create policy pet_objects_read_visible_photo on storage.objects for select to authenticated
    using (bucket_id = 'pet-photos' and (
        exists (
            select 1 from public.pet_photos photo
            where photo.provider = 'supabase' and photo.bucket = objects.bucket_id
              and photo.object_key = objects.name
        )
        or exists (
            select 1 from public.pets pet
            where pet.id::text = (storage.foldername(objects.name))[1]
              and app_private.manages_shelter(pet.shelter_id)
        )
    ));
create policy pet_objects_upload_managed on storage.objects for insert to authenticated
    with check (
        bucket_id = 'pet-photos' and cardinality(storage.foldername(objects.name)) = 1 and exists (
            select 1 from public.pets pet
            where pet.id::text = (storage.foldername(objects.name))[1]
              and app_private.manages_shelter(pet.shelter_id)
        )
    );
create policy pet_objects_delete_managed on storage.objects for delete to authenticated
    using (bucket_id = 'pet-photos' and exists (
        select 1 from public.pets pet
        where pet.id::text = (storage.foldername(objects.name))[1]
          and app_private.manages_shelter(pet.shelter_id)
    ));

create policy identity_objects_read_owner_or_admin on storage.objects for select to authenticated
    using (bucket_id = 'identity-documents' and (
        (storage.foldername(objects.name))[1] = (select auth.uid())::text
        or ((select app_private.is_admin()) and exists (
            select 1 from public.identity_documents document
            join public.identity_verifications verification on verification.id = document.verification_id
            where document.provider = 'supabase' and document.bucket = objects.bucket_id
              and document.object_key = objects.name and verification.status <> 'draft'
        ))
    ));
create policy identity_objects_upload_own_draft on storage.objects for insert to authenticated
    with check (
        bucket_id = 'identity-documents' and cardinality(storage.foldername(objects.name)) = 2
        and (storage.foldername(objects.name))[1] = (select auth.uid())::text
        and exists (
            select 1 from public.identity_verifications verification
            where verification.id::text = (storage.foldername(objects.name))[2]
              and verification.profile_id = (select auth.uid()) and verification.status = 'draft'
        )
    );
create policy identity_objects_delete_own_draft on storage.objects for delete to authenticated
    using (
        bucket_id = 'identity-documents' and (storage.foldername(objects.name))[1] = (select auth.uid())::text
        and exists (
            select 1 from public.identity_verifications verification
            where verification.id::text = (storage.foldername(objects.name))[2]
              and verification.profile_id = (select auth.uid()) and verification.status = 'draft'
        )
    );

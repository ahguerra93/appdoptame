-- Scope identity capture and review to one pending shelter registration.
alter table public.shelters
    add constraint shelters_id_representative_key unique (id, representative_id);
alter table public.identity_verifications
    add column shelter_id uuid,
    add constraint identity_verifications_shelter_owner_fk
        foreign key (shelter_id, profile_id) references public.shelters (id, representative_id),
    add constraint identity_verifications_one_request_type
        check (num_nonnulls(adoption_request_id, shelter_id) <= 1);

drop index public.identity_verifications_one_open_attempt_idx;
drop index public.identity_verifications_one_approval_idx;
create unique index identity_verifications_one_active_shelter_attempt_idx
    on public.identity_verifications (shelter_id)
    where shelter_id is not null and status in ('draft', 'pending', 'approved');

create function app_private.start_shelter_identity(p_shelter_id uuid)
returns public.identity_verifications
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_profile();
    shelter public.shelters;
    verification public.identity_verifications;
begin
    select * into shelter from public.shelters
    where id = p_shelter_id and representative_id = actor for update;
    if not found then
        raise exception 'Shelter registration unavailable' using errcode = '42501';
    end if;
    if shelter.status <> 'pending' then
        raise exception 'Only pending shelter registrations can start verification' using errcode = '22023';
    end if;
    select * into verification from public.identity_verifications
    where shelter_id = shelter.id and status in ('draft', 'pending', 'approved');
    if found then
        return verification;
    end if;
    insert into public.identity_verifications (profile_id, shelter_id)
    values (actor, shelter.id) returning * into verification;
    return verification;
end;
$$;

create function public.start_shelter_identity(p_shelter_id uuid)
returns public.identity_verifications language sql security invoker set search_path = ''
as $$ select app_private.start_shelter_identity(p_shelter_id); $$;

revoke execute on function app_private.start_shelter_identity(uuid), public.start_shelter_identity(uuid)
    from public, anon, authenticated;
grant execute on function app_private.start_shelter_identity(uuid), public.start_shelter_identity(uuid)
    to authenticated;

-- Preserve historical rows while retiring standalone capture.
revoke execute on function app_private.start_identity_verification(), public.start_identity_verification()
    from public, anon, authenticated;

create function app_private.can_review_shelter_identity(p_verification_id uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
    select app_private.is_admin() and exists (
        select 1
        from public.identity_verifications v
        join public.shelters s on s.id = v.shelter_id and s.representative_id = v.profile_id
        where v.id = p_verification_id and v.status = 'pending' and s.status = 'pending'
    );
$$;

revoke execute on function app_private.can_review_shelter_identity(uuid) from public, anon, authenticated;
grant execute on function app_private.can_review_shelter_identity(uuid) to authenticated;

alter policy identity_verifications_read_owner_or_admin on public.identity_verifications
    using (
        profile_id = (select auth.uid())
        or (shelter_id is not null and status <> 'draft' and (select app_private.is_admin()))
        or app_private.can_review_adoption_identity(id)
    );

alter policy identity_documents_read_visible_attempt on public.identity_documents
    using (
        exists (
            select 1 from public.identity_verifications v
            where v.id = verification_id and v.profile_id = (select auth.uid())
        )
        or app_private.can_review_adoption_identity(verification_id)
        or app_private.can_review_shelter_identity(verification_id)
    );

alter policy identity_objects_read_owner_or_admin on storage.objects
    using (
        bucket_id = 'identity-documents' and (
            (storage.foldername(objects.name))[1] = (select auth.uid())::text
            or exists (
                select 1 from public.identity_documents d
                where d.provider = 'supabase' and d.bucket = objects.bucket_id and d.object_key = objects.name
                  and (
                      app_private.can_review_adoption_identity(d.verification_id)
                      or app_private.can_review_shelter_identity(d.verification_id)
                  )
            )
        )
    );

-- Keep ownership checks for draft cleanup. Uploads must also belong to a
-- request that is still collecting identity documents.
create function app_private.can_upload_request_identity(p_verification_id text)
returns boolean
language sql stable security definer set search_path = ''
as $$
    select exists (
        select 1 from public.identity_verifications v
        where v.id::text = p_verification_id and v.profile_id = auth.uid() and v.status = 'draft'
          and (
              exists (
                  select 1 from public.adoption_requests r
                  where r.id = v.adoption_request_id and r.verification_id = v.id
                    and r.status = 'awaiting_verification'
              )
              or exists (
                  select 1 from public.shelters s where s.id = v.shelter_id and s.status = 'pending'
              )
          )
    );
$$;

revoke execute on function app_private.can_upload_request_identity(text) from public, anon, authenticated;
grant execute on function app_private.can_upload_request_identity(text) to authenticated;

alter policy identity_documents_insert_own_draft on public.identity_documents
    with check (
        provider = 'supabase' and bucket = 'identity-documents'
        and split_part(object_key, '/', 1) = (select auth.uid())::text
        and split_part(object_key, '/', 2) = verification_id::text
        and app_private.can_upload_request_identity(verification_id::text)
        and app_private.can_edit_identity_draft(verification_id::text)
    );

alter policy identity_objects_upload_own_draft on storage.objects
    with check (
        bucket_id = 'identity-documents' and cardinality(storage.foldername(objects.name)) = 2
        and (storage.foldername(objects.name))[1] = (select auth.uid())::text
        and app_private.can_upload_request_identity((storage.foldername(objects.name))[2])
        and app_private.can_edit_identity_draft((storage.foldername(objects.name))[2])
    );

create or replace function app_private.submit_identity_verification(p_verification_id uuid)
returns public.identity_verifications
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_profile();
    verification public.identity_verifications;
    request public.adoption_requests;
    shelter public.shelters;
begin
    select * into verification from public.identity_verifications
    where id = p_verification_id and profile_id = actor;
    if not found then
        raise exception 'Verification unavailable' using errcode = '42501';
    end if;
    if verification.adoption_request_id is not null then
        select * into request from public.adoption_requests
        where id = verification.adoption_request_id and verification_id = verification.id
          and applicant_id = actor for update;
        if not found then
            raise exception 'Application unavailable' using errcode = '42501';
        end if;
    elsif verification.shelter_id is not null then
        select * into shelter from public.shelters
        where id = verification.shelter_id and representative_id = actor for update;
        if not found then
            raise exception 'Shelter registration unavailable' using errcode = '42501';
        end if;
    else
        raise exception 'A registration or adoption request is required' using errcode = '22023';
    end if;
    select * into verification from public.identity_verifications
    where id = p_verification_id and profile_id = actor for update;
    if not found then
        raise exception 'Verification unavailable' using errcode = '42501';
    end if;
    if verification.status in ('pending','approved') then
        return verification;
    end if;
    if verification.adoption_request_id is not null and request.status <> 'awaiting_verification' then
        raise exception 'Application is not awaiting verification' using errcode = '22023';
    end if;
    if verification.shelter_id is not null and shelter.status <> 'pending' then
        raise exception 'Shelter registration is not pending' using errcode = '22023';
    end if;
    if verification.status <> 'draft' then
        raise exception 'Only a draft verification can be submitted' using errcode = '22023';
    end if;
    if not app_private.identity_documents_complete(verification.id) then
        raise exception 'Both identity image files are required' using errcode = '22023';
    end if;
    update public.identity_verifications set status = 'pending', submitted_at = clock_timestamp()
    where id = verification.id returning * into verification;
    if verification.adoption_request_id is not null then
        insert into public.notifications (profile_id, event_type, data)
        select s.representative_id, 'adoption_requested',
            jsonb_build_object('request_id', request.id, 'pet_id', request.pet_id)
        from public.pets p join public.shelters s on s.id = p.shelter_id
        where p.id = request.pet_id;
    end if;
    return verification;
end;
$$;

create or replace function app_private.review_identity_verification(
    p_verification_id uuid, p_approved boolean, p_rejection_reason text
)
returns public.identity_verifications
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_admin();
    verification public.identity_verifications;
    shelter public.shelters;
    decision public.identity_status;
begin
    if p_approved is null or (not p_approved and nullif(btrim(p_rejection_reason), '') is null) then
        raise exception 'A decision and a reason for rejection are required' using errcode = '22023';
    end if;
    decision := case when p_approved then 'approved' else 'rejected' end;
    select s.* into shelter from public.shelters s
    join public.identity_verifications v on v.shelter_id = s.id and v.profile_id = s.representative_id
    where v.id = p_verification_id for update of s;
    if not found then
        raise exception 'Shelter verification unavailable' using errcode = '22023';
    end if;
    select * into verification from public.identity_verifications
    where id = p_verification_id and shelter_id = shelter.id for update;
    if verification.status = decision then
        return verification;
    end if;
    if shelter.status <> 'pending' or verification.status <> 'pending' then
        raise exception 'Only a pending verification can be reviewed' using errcode = '22023';
    end if;
    if p_approved and not app_private.identity_documents_complete(verification.id) then
        raise exception 'Both identity image files are required for approval' using errcode = '22023';
    end if;
    update public.identity_verifications
    set status = decision, reviewed_by = actor, reviewed_at = clock_timestamp(),
        rejection_reason = case when p_approved then null else btrim(p_rejection_reason) end
    where id = verification.id returning * into verification;

    insert into public.notifications (profile_id, event_type, data)
    values (shelter.representative_id, 'identity_reviewed',
        jsonb_build_object('shelter_id', shelter.id, 'verification_id', verification.id, 'status', decision));

    return verification;
end;
$$;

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
    update public.shelters set status = decision, reviewed_by = actor,
        reviewed_at = clock_timestamp(),
        rejection_reason = case when p_approved then null else btrim(p_rejection_reason) end
    where id = shelter.id returning * into shelter;
    insert into public.notifications (profile_id, event_type, data)
    values (shelter.representative_id, 'shelter_reviewed', jsonb_build_object('shelter_id', shelter.id, 'status', decision));
    return shelter;
end;
$$;

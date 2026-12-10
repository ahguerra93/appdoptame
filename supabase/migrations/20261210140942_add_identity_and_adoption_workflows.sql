-- Public RPCs use invoker wrappers. Privileged implementations live in an unexposed schema.
create function app_private.require_profile()
returns uuid
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := auth.uid();
begin
    perform 1 from public.profiles where id = actor for no key update;
    if not found then
        raise exception 'A user profile is required' using errcode = '42501';
    end if;
    return actor;
end;
$$;

create function app_private.require_admin()
returns uuid
language plpgsql security definer set search_path = ''
as $$
begin
    if not app_private.is_admin() then
        raise exception 'Admin permission required' using errcode = '42501';
    end if;
    return app_private.require_profile();
end;
$$;

create function app_private.identity_documents_complete(verification uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
    select count(*) = 2
    from public.identity_documents d
    join public.identity_verifications v on v.id = d.verification_id
    join storage.objects o on o.bucket_id = d.bucket and o.name = d.object_key
    where d.verification_id = verification
      and d.provider = 'supabase' and d.bucket = 'identity-documents'
      and split_part(d.object_key, '/', 1) = v.profile_id::text
      and split_part(d.object_key, '/', 2) = v.id::text;
$$;

-- Serialize document changes and submission on the verification row.
create function app_private.can_edit_identity_draft(verification text)
returns boolean
language plpgsql security definer set search_path = ''
as $$
begin
    perform 1 from public.identity_verifications
    where id::text = verification and profile_id = auth.uid() and status = 'draft'
    for update;
    return found;
end;
$$;

alter policy identity_documents_insert_own_draft on public.identity_documents
    with check (
        provider = 'supabase' and bucket = 'identity-documents'
        and split_part(object_key, '/', 1) = (select auth.uid())::text
        and split_part(object_key, '/', 2) = verification_id::text
        and app_private.can_edit_identity_draft(verification_id::text)
    );
alter policy identity_documents_delete_own_draft on public.identity_documents
    using (app_private.can_edit_identity_draft(verification_id::text));
alter policy identity_objects_upload_own_draft on storage.objects
    with check (
        bucket_id = 'identity-documents' and cardinality(storage.foldername(objects.name)) = 2
        and (storage.foldername(objects.name))[1] = (select auth.uid())::text
        and app_private.can_edit_identity_draft((storage.foldername(objects.name))[2])
    );
alter policy identity_objects_delete_own_draft on storage.objects
    using (
        bucket_id = 'identity-documents' and (storage.foldername(objects.name))[1] = (select auth.uid())::text
        and app_private.can_edit_identity_draft((storage.foldername(objects.name))[2])
    );

-- One entry point reuses an approved, pending, or draft attempt.
revoke insert (profile_id) on public.identity_verifications from authenticated;

create function app_private.start_identity_verification()
returns public.identity_verifications
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_profile();
    verification public.identity_verifications;
begin
    select * into verification from public.identity_verifications
    where profile_id = actor and status in ('approved', 'pending', 'draft')
    order by (status = 'approved') desc, created_at desc limit 1;
    if not found then
        insert into public.identity_verifications (profile_id) values (actor)
        returning * into verification;
    end if;
    return verification;
end;
$$;

create function app_private.submit_identity_verification(p_verification_id uuid)
returns public.identity_verifications
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_profile();
    verification public.identity_verifications;
begin
    select * into verification from public.identity_verifications
    where id = p_verification_id and profile_id = actor for update;
    if not found then
        raise exception 'Verification unavailable' using errcode = '42501';
    end if;
    if verification.status in ('pending','approved') then
        return verification;
    end if;
    if verification.status <> 'draft' then
        raise exception 'Only a draft verification can be submitted' using errcode = '22023';
    end if;
    if not app_private.identity_documents_complete(verification.id) then
        raise exception 'Both identity image files are required' using errcode = '22023';
    end if;
    update public.identity_verifications set status = 'pending', submitted_at = clock_timestamp()
    where id = verification.id returning * into verification;
    return verification;
end;
$$;

create function app_private.review_identity_verification(
    p_verification_id uuid, p_approved boolean, p_rejection_reason text
)
returns public.identity_verifications
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_admin();
    verification public.identity_verifications;
    request public.adoption_requests;
    recipient uuid;
    decision public.identity_status;
begin
    if p_approved is null or (not p_approved and nullif(btrim(p_rejection_reason), '') is null) then
        raise exception 'A decision and a reason for rejection are required' using errcode = '22023';
    end if;
    decision := case when p_approved then 'approved' else 'rejected' end;
    select profile_id into recipient from public.identity_verifications where id = p_verification_id;
    perform 1 from public.profiles where id = recipient for no key update;
    select * into verification from public.identity_verifications where id = p_verification_id for update;
    if not found then
        raise exception 'Verification unavailable' using errcode = '22023';
    end if;
    if verification.status = decision then
        return verification;
    end if;
    if verification.status <> 'pending' then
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
    values (recipient, 'identity_reviewed', jsonb_build_object('verification_id', verification.id, 'status', decision));

    if p_approved then
        for request in
            update public.adoption_requests set status = 'pending', verification_id = verification.id
            where applicant_id = recipient and status = 'awaiting_verification'
            returning *
        loop
            insert into public.adoption_status_history (request_id, from_status, to_status, changed_by)
            values (request.id, 'awaiting_verification', 'pending', actor);
            insert into public.notifications (profile_id, event_type, data)
            select s.representative_id, 'adoption_requested', jsonb_build_object('request_id', request.id, 'pet_id', request.pet_id)
            from public.pets p join public.shelters s on s.id = p.shelter_id where p.id = request.pet_id;
        end loop;
    end if;
    return verification;
end;
$$;

create function app_private.review_shelter(p_shelter_id uuid, p_approved boolean, p_rejection_reason text)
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
        where profile_id = shelter.representative_id and status = 'approved'
    ) then
        raise exception 'Representative identity must be approved first' using errcode = '22023';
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

create function app_private.resubmit_shelter(p_shelter_id uuid)
returns public.shelters
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_profile();
    shelter public.shelters;
begin
    select * into shelter from public.shelters where id = p_shelter_id and representative_id = actor for update;
    if not found then
        raise exception 'Shelter unavailable' using errcode = '42501';
    end if;
    if shelter.status = 'pending' then
        return shelter;
    end if;
    if shelter.status <> 'rejected' then
        raise exception 'Only rejected shelters can be resubmitted' using errcode = '22023';
    end if;
    update public.shelters set status = 'pending', reviewed_by = null, reviewed_at = null, rejection_reason = null
    where id = shelter.id returning * into shelter;
    return shelter;
end;
$$;

create function app_private.pet_is_reserved(p_pet_id uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
    select exists (select 1 from public.adoption_requests where pet_id = p_pet_id and status = 'in_progress');
$$;

create function app_private.set_pet_publication(p_pet_id uuid, p_publish boolean)
returns public.pets
language plpgsql security definer set search_path = ''
as $$
declare
    pet public.pets;
begin
    select * into pet from public.pets where id = p_pet_id for no key update;
    if not found or not app_private.manages_shelter(pet.shelter_id) then
        raise exception 'Pet unavailable' using errcode = '42501';
    end if;
    if p_publish is null then
        raise exception 'Publication decision required' using errcode = '22023';
    end if;
    if pet.listing_status = 'adopted' or app_private.pet_is_reserved(pet.id) then
        raise exception 'An adopted or reserved pet cannot change publication status' using errcode = '22023';
    end if;
    if (p_publish and pet.listing_status = 'listed') or (not p_publish and pet.listing_status = 'archived') then
        return pet;
    end if;
    update public.pets
    set listing_status = case when p_publish then 'listed'::public.pet_listing_status else 'archived'::public.pet_listing_status end,
        published_at = case when p_publish then clock_timestamp() else published_at end
    where id = pet.id returning * into pet;
    return pet;
end;
$$;

-- Adopters retain access to their pet details for existing requests.
alter policy pets_read_catalog_or_managed on public.pets using (
    (listing_status = 'listed' and app_private.shelter_is_approved(shelter_id))
    or app_private.manages_shelter(shelter_id)
    or exists (select 1 from public.adoption_requests where pet_id = pets.id and applicant_id = (select auth.uid()))
);

create view public.available_pets with (security_invoker = true) as
select pet.* from public.pets pet
where pet.listing_status = 'listed'
  and app_private.shelter_is_approved(pet.shelter_id)
  and not app_private.pet_is_reserved(pet.id);

revoke all on public.available_pets from public, anon, authenticated;
grant select on public.available_pets to authenticated;

create function app_private.submit_adoption_request(p_pet_id uuid, p_home_visit_consented boolean)
returns public.adoption_requests
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_profile();
    pet public.pets;
    request public.adoption_requests;
    approved_identity uuid;
    representative uuid;
begin
    select * into pet from public.pets where id = p_pet_id for no key update;
    if not found or not app_private.shelter_is_approved(pet.shelter_id) then
        raise exception 'Pet unavailable' using errcode = '22023';
    end if;
    select representative_id into representative from public.shelters where id = pet.shelter_id;
    if representative = actor then
        raise exception 'A shelter cannot apply to adopt its own pet' using errcode = '22023';
    end if;
    select * into request from public.adoption_requests
    where pet_id = pet.id and applicant_id = actor and status in ('awaiting_verification','pending','in_progress');
    if found then
        return request;
    end if;
    if pet.listing_status <> 'listed' or app_private.pet_is_reserved(pet.id) then
        raise exception 'Pet is not accepting applications' using errcode = '22023';
    end if;
    if not exists (
        select 1 from public.profiles where id = actor
        and nullif(btrim(first_name), '') is not null and nullif(btrim(first_surname), '') is not null
        and phone is not null and birth_date is not null
        and nullif(btrim(address), '') is not null and nullif(btrim(city), '') is not null
    ) then
        raise exception 'Complete your profile before applying' using errcode = '22023';
    end if;
    select id into approved_identity from public.identity_verifications where profile_id = actor and status = 'approved';
    insert into public.adoption_requests (pet_id, applicant_id, verification_id, status, home_visit_consented_at)
    values (pet.id, actor, approved_identity,
        case when approved_identity is null then 'awaiting_verification'::public.adoption_status else 'pending'::public.adoption_status end,
        case when p_home_visit_consented then clock_timestamp() end)
    returning * into request;
    insert into public.adoption_status_history (request_id, to_status, changed_by)
    values (request.id, request.status, actor);
    if approved_identity is not null then
        insert into public.notifications (profile_id, event_type, data)
        values (representative, 'adoption_requested', jsonb_build_object('request_id', request.id, 'pet_id', pet.id));
    end if;
    return request;
end;
$$;

create function app_private.change_adoption(p_request_id uuid, p_target public.adoption_status)
returns public.adoption_requests
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := auth.uid();
    pet public.pets;
    request public.adoption_requests;
    previous_status public.adoption_status;
    decision_at timestamptz;
    target_pet uuid;
    waiting record;
begin
    select pet_id into target_pet from public.adoption_requests where id = p_request_id;
    -- Serialize all applications and decisions on this pet.
    select * into pet from public.pets where id = target_pet for no key update;
    if not found or not app_private.manages_shelter(pet.shelter_id) then
        raise exception 'Request unavailable' using errcode = '42501';
    end if;
    select * into request from public.adoption_requests where id = p_request_id for update;
    if not found then
        raise exception 'Request unavailable' using errcode = '42501';
    end if;
    if p_target is null or p_target not in ('in_progress','rejected','completed','cancelled') then
        raise exception 'Unsupported adoption transition' using errcode = '22023';
    end if;
    if request.status = p_target then
        return request;
    end if;
    previous_status := request.status;
    decision_at := clock_timestamp();
    if p_target = 'in_progress' then
        if previous_status <> 'pending' or pet.listing_status <> 'listed'
            or app_private.pet_is_reserved(pet.id) then
            raise exception 'Pet or request is not available for acceptance' using errcode = '22023';
        end if;
        if not exists (
            select 1 from public.identity_verifications
            where id = request.verification_id and profile_id = request.applicant_id and status = 'approved'
        ) then
            raise exception 'Applicant identity must be approved' using errcode = '22023';
        end if;
    elsif p_target = 'rejected' then
        if previous_status <> 'pending' then
            raise exception 'Only a pending request can be rejected' using errcode = '22023';
        end if;
    elsif previous_status <> 'in_progress' then
        raise exception 'Only an in-progress adoption can be completed or cancelled' using errcode = '22023';
    end if;

    update public.adoption_requests set status = p_target,
        approved_at = case when p_target = 'in_progress' then decision_at else approved_at end,
        review_due_at = case when p_target = 'in_progress' then decision_at + interval '336 hours' else review_due_at end,
        closed_at = case when p_target in ('rejected','completed','cancelled') then decision_at end
    where id = request.id returning * into request;
    insert into public.adoption_status_history (request_id, from_status, to_status, changed_by)
    values (request.id, previous_status, p_target, actor);
    insert into public.notifications (profile_id, event_type, data)
    values (request.applicant_id, 'adoption_status_changed',
        jsonb_build_object('request_id', request.id, 'pet_id', pet.id, 'status', p_target));

    if p_target = 'completed' then
        update public.pets set listing_status = 'adopted' where id = pet.id;
        for waiting in
            select id, applicant_id, status from public.adoption_requests
            where pet_id = pet.id and status in ('pending','awaiting_verification') for update
        loop
            update public.adoption_requests set status = 'closed_unavailable', closed_at = decision_at where id = waiting.id;
            insert into public.adoption_status_history (request_id, from_status, to_status, changed_by)
            values (waiting.id, waiting.status, 'closed_unavailable', actor);
            insert into public.notifications (profile_id, event_type, data)
            values (waiting.applicant_id, 'adoption_status_changed',
                jsonb_build_object('request_id', waiting.id, 'pet_id', pet.id, 'status', 'closed_unavailable'));
        end loop;
    end if;
    return request;
end;
$$;

-- Public functions delegate to the checked implementations. Keep private helper
-- functions inaccessible unless they are required by a policy or wrapper.
create function public.start_identity_verification()
returns public.identity_verifications language sql security invoker set search_path = ''
as $$ select app_private.start_identity_verification(); $$;
create function public.submit_identity_verification(p_verification_id uuid)
returns public.identity_verifications language sql security invoker set search_path = ''
as $$ select app_private.submit_identity_verification(p_verification_id); $$;
create function public.review_identity_verification(p_verification_id uuid, p_approved boolean, p_rejection_reason text default null)
returns public.identity_verifications language sql security invoker set search_path = ''
as $$ select app_private.review_identity_verification(p_verification_id, p_approved, p_rejection_reason); $$;
create function public.review_shelter(p_shelter_id uuid, p_approved boolean, p_rejection_reason text default null)
returns public.shelters language sql security invoker set search_path = ''
as $$ select app_private.review_shelter(p_shelter_id, p_approved, p_rejection_reason); $$;
create function public.resubmit_shelter(p_shelter_id uuid)
returns public.shelters language sql security invoker set search_path = ''
as $$ select app_private.resubmit_shelter(p_shelter_id); $$;
create function public.set_pet_publication(p_pet_id uuid, p_publish boolean)
returns public.pets language sql security invoker set search_path = ''
as $$ select app_private.set_pet_publication(p_pet_id, p_publish); $$;
create function public.submit_adoption_request(p_pet_id uuid, p_home_visit_consented boolean default false)
returns public.adoption_requests language sql security invoker set search_path = ''
as $$ select app_private.submit_adoption_request(p_pet_id, p_home_visit_consented); $$;
create function public.accept_adoption(p_request_id uuid)
returns public.adoption_requests language sql security invoker set search_path = ''
as $$ select app_private.change_adoption(p_request_id, 'in_progress'); $$;
create function public.reject_adoption(p_request_id uuid)
returns public.adoption_requests language sql security invoker set search_path = ''
as $$ select app_private.change_adoption(p_request_id, 'rejected'); $$;
create function public.complete_adoption(p_request_id uuid)
returns public.adoption_requests language sql security invoker set search_path = ''
as $$ select app_private.change_adoption(p_request_id, 'completed'); $$;
create function public.cancel_adoption(p_request_id uuid)
returns public.adoption_requests language sql security invoker set search_path = ''
as $$ select app_private.change_adoption(p_request_id, 'cancelled'); $$;

revoke execute on function app_private.require_profile(), app_private.require_admin(),
    app_private.identity_documents_complete(uuid), app_private.can_edit_identity_draft(text),
    app_private.start_identity_verification(), app_private.submit_identity_verification(uuid),
    app_private.review_identity_verification(uuid, boolean, text), app_private.review_shelter(uuid, boolean, text),
    app_private.resubmit_shelter(uuid), app_private.pet_is_reserved(uuid), app_private.set_pet_publication(uuid, boolean),
    app_private.submit_adoption_request(uuid, boolean), app_private.change_adoption(uuid, public.adoption_status)
    from public, anon, authenticated;

grant execute on function app_private.can_edit_identity_draft(text), app_private.start_identity_verification(),
    app_private.submit_identity_verification(uuid), app_private.review_identity_verification(uuid, boolean, text),
    app_private.review_shelter(uuid, boolean, text), app_private.resubmit_shelter(uuid),
    app_private.pet_is_reserved(uuid), app_private.set_pet_publication(uuid, boolean),
    app_private.submit_adoption_request(uuid, boolean), app_private.change_adoption(uuid, public.adoption_status)
    to authenticated;

revoke execute on function public.start_identity_verification(), public.submit_identity_verification(uuid),
    public.review_identity_verification(uuid, boolean, text), public.review_shelter(uuid, boolean, text),
    public.resubmit_shelter(uuid), public.set_pet_publication(uuid, boolean), public.submit_adoption_request(uuid, boolean),
    public.accept_adoption(uuid), public.reject_adoption(uuid), public.complete_adoption(uuid), public.cancel_adoption(uuid)
    from public, anon, authenticated;
grant execute on function public.start_identity_verification(), public.submit_identity_verification(uuid),
    public.review_identity_verification(uuid, boolean, text), public.review_shelter(uuid, boolean, text),
    public.resubmit_shelter(uuid), public.set_pet_publication(uuid, boolean), public.submit_adoption_request(uuid, boolean),
    public.accept_adoption(uuid), public.reject_adoption(uuid), public.complete_adoption(uuid), public.cancel_adoption(uuid)
    to authenticated;

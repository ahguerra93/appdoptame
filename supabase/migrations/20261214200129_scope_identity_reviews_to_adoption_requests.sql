-- Adoption identity attempts belong to exactly one application. Existing
-- account-level attempts remain available to the legacy shelter-registration flow.
alter table public.adoption_requests
    add constraint adoption_requests_id_applicant_key unique (id, applicant_id);
alter table public.identity_verifications
    add column adoption_request_id uuid,
    add constraint identity_verifications_adoption_owner_fk
        foreign key (adoption_request_id, profile_id)
        references public.adoption_requests (id, applicant_id);

drop index public.identity_verifications_one_open_attempt_idx;
drop index public.identity_verifications_one_approval_idx;
create unique index identity_verifications_one_open_attempt_idx
    on public.identity_verifications (profile_id)
    where adoption_request_id is null and status in ('draft', 'pending');
create unique index identity_verifications_one_approval_idx
    on public.identity_verifications (profile_id)
    where adoption_request_id is null and status = 'approved';
create unique index identity_verifications_one_active_adoption_attempt_idx
    on public.identity_verifications (adoption_request_id)
    where adoption_request_id is not null and status in ('draft', 'pending', 'approved');

create function app_private.can_review_adoption_identity(p_verification_id uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
    select exists (
        select 1
        from public.identity_verifications v
        join public.adoption_requests r on r.id = v.adoption_request_id and r.verification_id = v.id
        join public.pets p on p.id = r.pet_id
        where v.id = p_verification_id and v.status = 'pending'
          and r.status = 'awaiting_verification'
          and app_private.manages_shelter(p.shelter_id)
    );
$$;

revoke execute on function app_private.can_review_adoption_identity(uuid) from public, anon, authenticated;
grant execute on function app_private.can_review_adoption_identity(uuid) to authenticated;

alter policy identity_verifications_read_owner_or_admin on public.identity_verifications
    using (
        profile_id = (select auth.uid())
        or (adoption_request_id is null and status <> 'draft' and (select app_private.is_admin()))
        or app_private.can_review_adoption_identity(id)
    );

alter policy identity_objects_read_owner_or_admin on storage.objects
    using (
        bucket_id = 'identity-documents' and (
            (storage.foldername(objects.name))[1] = (select auth.uid())::text
            or exists (
                select 1
                from public.identity_documents d
                join public.identity_verifications v on v.id = d.verification_id
                where d.provider = 'supabase' and d.bucket = objects.bucket_id
                  and d.object_key = objects.name
                  and (
                      app_private.can_review_adoption_identity(v.id)
                      or (v.adoption_request_id is null and v.status <> 'draft' and (select app_private.is_admin()))
                  )
            )
        )
    );

create function app_private.start_adoption_identity(p_request_id uuid)
returns public.identity_verifications
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_profile();
    request public.adoption_requests;
    verification public.identity_verifications;
begin
    select * into request from public.adoption_requests
    where id = p_request_id and applicant_id = actor for update;
    if not found then
        raise exception 'Application unavailable' using errcode = '42501';
    end if;
    if request.status <> 'awaiting_verification' then
        raise exception 'Application is not awaiting verification' using errcode = '22023';
    end if;
    select * into verification from public.identity_verifications
    where id = request.verification_id and adoption_request_id = request.id
      and status in ('draft', 'pending');
    if found then
        return verification;
    end if;
    insert into public.identity_verifications (profile_id, adoption_request_id)
    values (actor, request.id) returning * into verification;
    update public.adoption_requests set verification_id = verification.id where id = request.id;
    return verification;
end;
$$;

create function app_private.review_adoption_identity(
    p_request_id uuid, p_verification_id uuid, p_approved boolean, p_rejection_reason text
)
returns public.identity_verifications
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := auth.uid();
    request public.adoption_requests;
    verification public.identity_verifications;
    decision public.identity_status;
begin
    select r.* into request
    from public.adoption_requests r join public.pets p on p.id = r.pet_id
    where r.id = p_request_id and app_private.manages_shelter(p.shelter_id)
    for update of r;
    if not found then
        raise exception 'Application unavailable' using errcode = '42501';
    end if;
    if p_approved is null or (not p_approved and nullif(btrim(p_rejection_reason), '') is null) then
        raise exception 'A decision and a reason for rejection are required' using errcode = '22023';
    end if;
    decision := case when p_approved then 'approved' else 'rejected' end;
    select * into verification from public.identity_verifications
    where id = p_verification_id and id = request.verification_id
      and adoption_request_id = request.id for update;
    if not found then
        raise exception 'Verification unavailable' using errcode = '22023';
    end if;
    if verification.status = decision then
        return verification;
    end if;
    if request.status <> 'awaiting_verification' or verification.status <> 'pending' then
        raise exception 'Only a submitted verification can be reviewed' using errcode = '22023';
    end if;
    if p_approved and not app_private.identity_documents_complete(verification.id) then
        raise exception 'Both identity image files are required for approval' using errcode = '22023';
    end if;
    update public.identity_verifications
    set status = decision, reviewed_by = actor, reviewed_at = clock_timestamp(),
        rejection_reason = case when p_approved then null else btrim(p_rejection_reason) end
    where id = verification.id returning * into verification;
    if p_approved then
        update public.adoption_requests set status = 'pending' where id = request.id;
        insert into public.adoption_status_history (request_id, from_status, to_status, changed_by)
        values (request.id, 'awaiting_verification', 'pending', actor);
    end if;
    insert into public.notifications (profile_id, event_type, data)
    values (request.applicant_id, 'identity_reviewed',
        jsonb_build_object('request_id', request.id, 'verification_id', verification.id, 'status', decision));
    return verification;
end;
$$;

create function public.start_adoption_identity(p_request_id uuid)
returns public.identity_verifications language sql security invoker set search_path = ''
as $$ select app_private.start_adoption_identity(p_request_id); $$;

create function public.review_adoption_identity(
    p_request_id uuid, p_verification_id uuid, p_approved boolean, p_rejection_reason text default null
)
returns public.identity_verifications language sql security invoker set search_path = ''
as $$ select app_private.review_adoption_identity(p_request_id, p_verification_id, p_approved, p_rejection_reason); $$;

revoke execute on function app_private.start_adoption_identity(uuid),
    public.start_adoption_identity(uuid), app_private.review_adoption_identity(uuid, uuid, boolean, text),
    public.review_adoption_identity(uuid, uuid, boolean, text) from public, anon, authenticated;
grant execute on function app_private.start_adoption_identity(uuid),
    public.start_adoption_identity(uuid), app_private.review_adoption_identity(uuid, uuid, boolean, text),
    public.review_adoption_identity(uuid, uuid, boolean, text) to authenticated;

-- Keep the existing shelter RPC projection. Pending identity reviews are visible
-- before adoption approval, with contact details withheld until identity approval.
create or replace function app_private.shelter_adoption_requests(shelter uuid)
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
language sql stable security definer set search_path = ''
as $$
    select r.id, r.pet_id, r.status, r.created_at, r.review_due_at,
        profile.first_name, profile.first_surname, profile.second_surname,
        case when v.status = 'approved' then profile.phone end,
        case when v.status = 'approved' then profile.city end
    from public.adoption_requests r
    join public.pets p on p.id = r.pet_id
    join public.profiles profile on profile.id = r.applicant_id
    join public.identity_verifications v on v.id = r.verification_id and v.profile_id = r.applicant_id
    where p.shelter_id = shelter and (select app_private.manages_shelter(shelter))
      and (
          (r.status <> 'awaiting_verification' and v.status = 'approved')
          or (r.status = 'awaiting_verification' and v.adoption_request_id = r.id and v.status = 'pending')
      );
$$;


create or replace function app_private.start_identity_verification()
returns public.identity_verifications
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_profile();
    verification public.identity_verifications;
begin
    select * into verification from public.identity_verifications
    where profile_id = actor and adoption_request_id is null and status in ('approved', 'pending', 'draft')
    order by (status = 'approved') desc, created_at desc limit 1;
    if not found then
        insert into public.identity_verifications (profile_id) values (actor)
        returning * into verification;
    end if;
    return verification;
end;
$$;

create or replace function app_private.submit_identity_verification(p_verification_id uuid)
returns public.identity_verifications
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_profile();
    verification public.identity_verifications;
    request public.adoption_requests;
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
    recipient uuid;
    decision public.identity_status;
begin
    if p_approved is null or (not p_approved and nullif(btrim(p_rejection_reason), '') is null) then
        raise exception 'A decision and a reason for rejection are required' using errcode = '22023';
    end if;
    decision := case when p_approved then 'approved' else 'rejected' end;
    select profile_id into recipient from public.identity_verifications where id = p_verification_id and adoption_request_id is null;
    perform 1 from public.profiles where id = recipient for no key update;
    select * into verification from public.identity_verifications where id = p_verification_id and adoption_request_id is null for update;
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
        where profile_id = shelter.representative_id and adoption_request_id is null and status = 'approved'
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

create or replace function app_private.submit_adoption_request(p_pet_id uuid, p_home_visit_consented boolean)
returns public.adoption_requests
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_profile();
    pet public.pets;
    request public.adoption_requests;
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
    insert into public.adoption_requests (pet_id, applicant_id, home_visit_consented_at)
    values (pet.id, actor, case when p_home_visit_consented then clock_timestamp() end)
    returning * into request;
    insert into public.adoption_status_history (request_id, to_status, changed_by)
    values (request.id, request.status, actor);
    return request;
end;
$$;

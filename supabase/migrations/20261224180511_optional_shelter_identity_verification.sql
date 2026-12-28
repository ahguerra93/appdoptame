-- Registration approval and representative identity verification are separate decisions.
create function app_private.shelter_contact_complete(p public.profiles)
returns boolean language sql immutable security invoker set search_path = ''
as $$
    select nullif(btrim(p.first_name), '') is not null
        and nullif(btrim(p.first_surname), '') is not null
        and p.phone is not null
        and p.birth_date is not null
        and nullif(btrim(p.address), '') is not null
        and ((nullif(btrim(p.city), '') is null) = (p.department is null));
$$;

create function app_private.shelter_data_complete(s public.shelters)
returns boolean language sql immutable security invoker set search_path = ''
as $$
    select nullif(btrim(s.name), '') is not null
        and nullif(btrim(s.phone), '') is not null
        and nullif(btrim(s.address), '') is not null
        and nullif(btrim(s.city), '') is not null;
$$;

create function app_private.shelter_registration_ready(p_shelter_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
    select exists (
        select 1 from public.shelters s
        join public.profiles p on p.id = s.representative_id
        where s.id = p_shelter_id
          and (s.representative_id = (select auth.uid()) or (select app_private.is_admin()))
          and s.status = 'pending'
          and app_private.shelter_data_complete(s)
          and app_private.shelter_contact_complete(p)
          and app_private.shelter_has_photo(s.id)
    );
$$;

create function public.registration_ready(public.shelters)
returns boolean language sql stable security invoker set search_path = ''
as $$ select app_private.shelter_registration_ready($1.id); $$;

revoke execute on function app_private.shelter_contact_complete(public.profiles),
    app_private.shelter_data_complete(public.shelters), app_private.shelter_registration_ready(uuid),
    public.registration_ready(public.shelters) from public, anon, authenticated;
grant execute on function app_private.shelter_contact_complete(public.profiles),
    app_private.shelter_data_complete(public.shelters), app_private.shelter_registration_ready(uuid),
    public.registration_ready(public.shelters) to authenticated;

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
    if p_approved and not app_private.shelter_registration_ready(shelter.id) then
        raise exception 'Complete shelter details, photos, and contact details are required for approval'
            using errcode = '22023';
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
        select s.*
        from public.shelters s
        where representative_id = (select auth.uid())
          and (p_shelter_id is null or id = p_shelter_id)
        order by (status = 'pending') desc, created_at desc, id desc
        limit 1
    ), identity_attempt as (
        select v.status
        from public.identity_verifications v
        join registration r on v.shelter_id = r.id and v.profile_id = r.representative_id
        order by (v.status <> 'rejected') desc, v.created_at desc, v.id desc
        limit 1
    ), steps as (
        select
            exists (
                select 1 from public.profiles p
                where p.id = (select auth.uid()) and app_private.shelter_contact_complete(p)
            ) as profile_completed,
            exists (select 1 from registration r where app_private.shelter_data_complete(r))
                as shelter_data_completed,
            exists (select 1 from registration r where app_private.shelter_has_photo(r.id))
                as shelter_photos_completed,
            exists (select 1 from registration where status = 'pending') as registration_pending
    )
    select jsonb_build_object(
        'shelter_id', (select id from registration),
        'shelter_status', (select status from registration),
        'profile_completed', profile_completed,
        'identity_verified', exists (select 1 from identity_attempt where status = 'approved'),
        'identity_status', (select status from identity_attempt),
        'shelter_data_completed', shelter_data_completed,
        'shelter_photos_completed', shelter_photos_completed,
        'ready_for_review', profile_completed and shelter_data_completed
            and shelter_photos_completed and registration_pending
    )
    from steps;
$$;

-- Management uses the same approved shelter as inventory and publishing.
create function public.approved_shelter_registration_readiness()
returns jsonb language sql stable security invoker set search_path = ''
as $$
    select public.shelter_registration_readiness(s.id)
    from public.shelters s
    where s.representative_id = (select auth.uid()) and s.status = 'approved'
    order by s.created_at, s.id
    limit 1;
$$;

revoke execute on function public.approved_shelter_registration_readiness()
    from public, anon, authenticated;
grant execute on function public.approved_shelter_registration_readiness() to authenticated;

create or replace function app_private.start_shelter_identity(p_shelter_id uuid)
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
    if shelter.status not in ('pending', 'approved') then
        raise exception 'Only pending or approved shelters can start verification' using errcode = '22023';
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

create or replace function app_private.can_review_shelter_identity(p_verification_id uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
    select app_private.is_admin() and exists (
        select 1
        from public.identity_verifications v
        join public.shelters s on s.id = v.shelter_id and s.representative_id = v.profile_id
        where v.id = p_verification_id and v.status = 'pending' and s.status in ('pending', 'approved')
    );
$$;

create or replace function app_private.can_upload_request_identity(p_verification_id text)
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
                  select 1 from public.shelters s where s.id = v.shelter_id and s.status in ('pending', 'approved')
              )
          )
    );
$$;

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
    if verification.shelter_id is not null and shelter.status not in ('pending', 'approved') then
        raise exception 'Shelter registration is unavailable for verification' using errcode = '22023';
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
    if shelter.status not in ('pending', 'approved') or verification.status <> 'pending' then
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

-- Expose the badge flag without exposing identity attempts or documents.
create function app_private.shelter_identity_verified(p_shelter_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
    select (select auth.uid()) is not null and exists (
        select 1 from public.shelters s
        join public.identity_verifications v on v.shelter_id = s.id and v.profile_id = s.representative_id
        where s.id = p_shelter_id and v.status = 'approved'
          and (s.status = 'approved' or s.representative_id = (select auth.uid()) or (select app_private.is_admin()))
    );
$$;

create function public.identity_verified(public.shelters)
returns boolean language sql stable security invoker set search_path = ''
as $$ select app_private.shelter_identity_verified($1.id); $$;

create function public.shelter_identity_in_review(public.shelters)
returns boolean language sql stable security invoker set search_path = ''
as $$
    select exists (
        select 1 from public.identity_verifications v
        where v.shelter_id = $1.id and v.status = 'pending'
    );
$$;

drop function public.list_approved_shelters();
drop function app_private.list_approved_shelters();

create function app_private.list_approved_shelters()
returns table (id uuid, name text, city text, identity_verified boolean)
language sql stable security definer set search_path = ''
as $$
    select s.id, s.name, s.city, app_private.shelter_identity_verified(s.id)
    from public.shelters s
    where s.status = 'approved' and (select auth.uid()) is not null;
$$;

create function public.list_approved_shelters()
returns table (id uuid, name text, city text, identity_verified boolean)
language sql stable security invoker set search_path = ''
as $$ select * from app_private.list_approved_shelters(); $$;

revoke execute on function app_private.shelter_identity_verified(uuid),
    public.identity_verified(public.shelters), public.shelter_identity_in_review(public.shelters),
    app_private.list_approved_shelters(), public.list_approved_shelters()
    from public, anon, authenticated, service_role;
grant execute on function app_private.shelter_identity_verified(uuid),
    public.identity_verified(public.shelters), public.shelter_identity_in_review(public.shelters),
    app_private.list_approved_shelters(), public.list_approved_shelters() to authenticated;

create function app_private.adoption_profile_completed(p_account_id uuid)
returns boolean
language sql stable security invoker set search_path = ''
as $$
    select exists (
        select 1 from public.profiles where id = p_account_id
          and nullif(btrim(first_name), '') is not null
          and nullif(btrim(first_surname), '') is not null
          and phone is not null and birth_date is not null
          and nullif(btrim(address), '') is not null
          and ((nullif(btrim(city), '') is null) = (department is null))
    );
$$;

create function app_private.save_adoption_request(
    p_pet_id uuid, p_home_visit_consented boolean, p_submit boolean
)
returns public.adoption_requests
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_profile();
    pet public.pets;
    request public.adoption_requests;
begin
    select * into pet from public.pets where id = p_pet_id for no key update;
    if not found then
        raise exception 'Pet unavailable' using errcode = '22023';
    end if;

    select * into request from public.adoption_requests
    where pet_id = pet.id and applicant_id = actor
      and (not p_submit or status in ('awaiting_verification', 'pending', 'in_progress'))
    order by (status in ('awaiting_verification', 'pending', 'in_progress')) desc,
        created_at desc, id desc
    limit 1 for update;
    if found then
        if p_submit and request.status = 'awaiting_verification'
                and not app_private.adoption_profile_completed(actor) then
            raise exception 'Complete your profile before applying' using errcode = '22023';
        end if;
        if p_submit and p_home_visit_consented and request.status = 'awaiting_verification'
                and request.home_visit_consented_at is null then
            update public.adoption_requests set home_visit_consented_at = clock_timestamp()
            where id = request.id returning * into request;
        end if;
        return request;
    end if;

    if not app_private.shelter_is_approved(pet.shelter_id) then
        raise exception 'Pet unavailable' using errcode = '22023';
    end if;
    if exists (select 1 from public.shelters where id = pet.shelter_id and representative_id = actor) then
        raise exception 'A shelter cannot apply to adopt its own pet' using errcode = '22023';
    end if;
    if pet.listing_status <> 'listed' or app_private.pet_is_reserved(pet.id) then
        raise exception 'Pet is not accepting applications' using errcode = '22023';
    end if;
    if p_submit and not app_private.adoption_profile_completed(actor) then
        raise exception 'Complete your profile before applying' using errcode = '22023';
    end if;

    insert into public.adoption_requests (pet_id, applicant_id, home_visit_consented_at)
    values (pet.id, actor, case when p_submit and p_home_visit_consented then clock_timestamp() end)
    returning * into request;
    insert into public.adoption_status_history (request_id, to_status, changed_by)
    values (request.id, request.status, actor);
    return request;
end;
$$;

create or replace function app_private.submit_adoption_request(p_pet_id uuid, p_home_visit_consented boolean)
returns public.adoption_requests
language sql security definer set search_path = ''
as $$ select app_private.save_adoption_request(p_pet_id, p_home_visit_consented, true); $$;

create function app_private.ensure_adoption_request(p_pet_id uuid)
returns uuid
language sql security definer set search_path = ''
as $$ select (app_private.save_adoption_request(p_pet_id, false, false)).id; $$;

create function public.ensure_adoption_request(p_pet_id uuid)
returns jsonb
language plpgsql security invoker set search_path = ''
as $$
declare
    request_id uuid;
begin
    request_id := app_private.ensure_adoption_request(p_pet_id);
    return public.adoption_request_readiness(p_request_id => request_id);
end;
$$;

revoke execute on function app_private.save_adoption_request(uuid, boolean, boolean),
    app_private.adoption_profile_completed(uuid), app_private.ensure_adoption_request(uuid),
    public.ensure_adoption_request(uuid) from public, anon, authenticated;
grant execute on function app_private.adoption_profile_completed(uuid),
    app_private.ensure_adoption_request(uuid), public.ensure_adoption_request(uuid) to authenticated;

create or replace function app_private.start_adoption_identity(p_request_id uuid)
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
    if not app_private.adoption_profile_completed(actor) then
        raise exception 'Complete your profile before applying' using errcode = '22023';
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

create or replace function public.adoption_request_readiness(
    p_request_id uuid default null,
    p_pet_id uuid default null
)
returns jsonb
language sql stable security invoker set search_path = ''
as $$
    with application as (
        select r.id, r.status, v.status as identity_status, v.submitted_at, v.rejection_reason
        from public.adoption_requests r
        left join public.identity_verifications v
            on v.id = r.verification_id and v.profile_id = r.applicant_id
        where r.applicant_id = (select auth.uid())
          and (p_request_id is not null or p_pet_id is not null)
          and (p_request_id is null or r.id = p_request_id)
          and (p_pet_id is null or r.pet_id = p_pet_id)
        order by (r.status in ('awaiting_verification', 'pending', 'in_progress')) desc,
            r.created_at desc, r.id desc
        limit 1
    )
    select jsonb_build_object(
        'request_id', (select id from application),
        'request_status', (select status from application),
        'profile_completed', app_private.adoption_profile_completed((select auth.uid())),
        'identity_status', (select identity_status from application),
        'identity_submitted', exists (select 1 from application where submitted_at is not null),
        'identity_verified', exists (select 1 from application where identity_status = 'approved'),
        'identity_rejection_reason', (select rejection_reason from application)
    );
$$;

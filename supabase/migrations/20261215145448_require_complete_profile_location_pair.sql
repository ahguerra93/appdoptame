-- A personal profile may omit location, or provide both city and department.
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
        and nullif(btrim(address), '') is not null
        and ((nullif(btrim(city), '') is null) = (department is null))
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
            exists (select 1 from registration where status = 'pending') as registration_pending
    )
    select jsonb_build_object(
        'shelter_id', (select id from registration),
        'shelter_status', (select status from registration),
        'profile_completed', profile_completed,
        'identity_verified', identity_verified,
        'shelter_data_completed', shelter_data_completed,
        'ready_for_review', profile_completed and identity_verified and shelter_data_completed and registration_pending
    )
    from steps;
$$;

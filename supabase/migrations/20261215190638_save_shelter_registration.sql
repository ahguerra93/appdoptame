alter table public.shelters alter column contact_email drop not null;

create function public.save_shelter_registration(
    p_name text,
    p_phone text,
    p_address text,
    p_city text,
    p_contact_email text default null,
    p_department public.bolivia_department default null,
    p_postal_code text default null,
    p_shelter_id uuid default null
)
returns public.shelters
language plpgsql security invoker set search_path = ''
as $$
declare
    actor uuid := auth.uid();
    shelter public.shelters;
begin
    if actor is null then
        raise exception 'Sign in to register a shelter' using errcode = '42501';
    end if;
    if nullif(btrim(p_name), '') is null or nullif(btrim(p_address), '') is null
        or nullif(btrim(p_city), '') is null or p_phone is null then
        raise exception 'Shelter details are required' using errcode = '22023';
    end if;

    if p_shelter_id is null then
        perform pg_catalog.pg_advisory_xact_lock(
            pg_catalog.hashtextextended('shelter-registration:' || actor::text, 0)
        );
        select * into shelter from public.shelters
        where representative_id = actor
        order by (status = 'pending') desc, created_at desc, id desc
        limit 1 for update;
    else
        select * into shelter from public.shelters
        where id = p_shelter_id and representative_id = actor for update;
        if not found then
            raise exception 'Shelter unavailable' using errcode = '42501';
        end if;
    end if;

    if shelter.status = 'approved' or (p_shelter_id is null and shelter.status = 'rejected') then
        return shelter;
    end if;
    if shelter.id is null then
        insert into public.shelters (representative_id, name, phone, address, city, contact_email, department, postal_code)
        values (actor, btrim(p_name), p_phone, btrim(p_address), btrim(p_city),
            nullif(btrim(p_contact_email), ''), p_department, nullif(btrim(p_postal_code), ''))
        returning * into shelter;
    else
        update public.shelters set name = btrim(p_name), phone = p_phone, address = btrim(p_address),
            city = btrim(p_city), contact_email = nullif(btrim(p_contact_email), ''),
            department = p_department, postal_code = nullif(btrim(p_postal_code), '')
        where id = shelter.id and representative_id = actor
        returning * into shelter;
    end if;
    return shelter;
end;
$$;

revoke execute on function public.save_shelter_registration(
    text, text, text, text, text, public.bolivia_department, text, uuid
) from public, anon, authenticated;
grant execute on function public.save_shelter_registration(
    text, text, text, text, text, public.bolivia_department, text, uuid
) to authenticated;

create or replace function public.shelter_registration_readiness(p_shelter_id uuid default null)
returns jsonb
language sql stable security invoker
set search_path = ''
as $$
    with registration as (
        select id, representative_id, status, name, phone, address, city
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

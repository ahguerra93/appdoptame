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
                  and nullif(btrim(city), '') is not null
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

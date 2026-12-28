create function public.adoption_request_readiness(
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
        'profile_completed', exists (
            select 1 from public.profiles
            where id = (select auth.uid())
              and nullif(btrim(first_name), '') is not null
              and nullif(btrim(first_surname), '') is not null
              and phone is not null and birth_date is not null
              and nullif(btrim(address), '') is not null
              and ((nullif(btrim(city), '') is null) = (department is null))
        ),
        'identity_status', (select identity_status from application),
        'identity_submitted', exists (select 1 from application where submitted_at is not null),
        'identity_verified', exists (select 1 from application where identity_status = 'approved'),
        'identity_rejection_reason', (select rejection_reason from application)
    );
$$;

revoke execute on function public.adoption_request_readiness(uuid, uuid) from public, anon, authenticated;
grant execute on function public.adoption_request_readiness(uuid, uuid) to authenticated;

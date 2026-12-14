-- Run after applying list_approved_shelters. All fixtures roll back.
begin;

do $$
declare
    adopter uuid := gen_random_uuid();
    representative uuid := gen_random_uuid();
    reviewer uuid := gen_random_uuid();
    approved_id uuid := gen_random_uuid();
    pending_id uuid := gen_random_uuid();
    rejected_id uuid := gen_random_uuid();
    directory_rows jsonb;
begin
    insert into auth.users (id, email)
    select id, id || '@example.test'
    from unnest(array[adopter, representative, reviewer]) as account(id);

    insert into public.profiles (id) values (adopter), (representative), (reviewer);

    insert into public.shelters (
        id, representative_id, name, contact_email, phone, address, city,
        status, reviewed_by, reviewed_at, rejection_reason
    )
    select id, representative, 'Directory test shelter', 'shelter@example.test',
        '+12025550100', 'Private test address', 'La Paz', status::public.shelter_status,
        case when status <> 'pending' then reviewer end,
        case when status <> 'pending' then now() end,
        case when status = 'rejected' then 'Test rejection' end
    from (values
        (approved_id, 'approved'), (pending_id, 'pending'), (rejected_id, 'rejected')
    ) as fixture(id, status);

    set local role anon;
    begin
        perform public.list_approved_shelters();
        raise exception 'Anonymous directory access was allowed';
    exception when insufficient_privilege then null;
    end;
    reset role;

    set local role authenticated;
    perform set_config('request.jwt.claim.sub', adopter::text, true);
    select jsonb_agg(to_jsonb(entry)) into directory_rows
    from public.list_approved_shelters() entry
    where entry.id in (approved_id, pending_id, rejected_id);

    if directory_rows is distinct from jsonb_build_array(jsonb_build_object(
        'id', approved_id, 'name', 'Directory test shelter', 'city', 'La Paz'
    )) then
        raise exception 'Unexpected shelter directory response';
    end if;

    if exists (
        select 1 from public.shelters
        where id in (approved_id, pending_id, rejected_id)
    ) then
        raise exception 'Adopter can read shelter onboarding records';
    end if;
    reset role;
end;
$$;

rollback;

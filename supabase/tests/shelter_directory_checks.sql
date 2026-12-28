-- Run after applying list_approved_shelters. All fixtures roll back.
begin;

do $$
declare
    adopter uuid := gen_random_uuid();
    representative uuid := gen_random_uuid();
    reviewer uuid := gen_random_uuid();
    approved_id uuid := gen_random_uuid();
    pending_id uuid := gen_random_uuid();
    incomplete_id uuid := gen_random_uuid();
    rejected_id uuid := gen_random_uuid();
    directory_rows jsonb;
begin
    insert into auth.users (id, email)
    select id, id || '@example.test'
    from unnest(array[adopter, representative, reviewer]) as account(id);

    insert into public.profiles (id) values (adopter), (representative), (reviewer);
    update public.profiles
    set first_name = 'QA', first_surname = 'Shelter', phone = '+59171234567',
        birth_date = date '1990-01-01' where id = representative;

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
        (approved_id, 'approved'), (pending_id, 'pending'),
        (rejected_id, 'rejected'), (incomplete_id, 'pending')
    ) as fixture(id, status);

    insert into storage.objects (bucket_id, name)
    select 'shelter-photos', id::text || '/directory-qa.jpg'
    from unnest(array[approved_id, pending_id, rejected_id]) as ids(id);
    insert into public.shelter_photos (shelter_id, provider, bucket, object_key, sort_order)
    select id, 'supabase', 'shelter-photos', id::text || '/directory-qa.jpg', 0
    from unnest(array[approved_id, pending_id, rejected_id]) as ids(id);

    set local role anon;
    begin
        perform public.list_approved_shelters();
        raise exception 'Anonymous directory access was allowed';
    exception when insufficient_privilege then null;
    end;
    reset role;

    set local role authenticated;
    perform set_config('request.jwt.claim.sub', adopter::text, true);
    select jsonb_object_agg(entry.id, to_jsonb(entry) - 'id') into directory_rows
    from public.list_approved_shelters() entry
    where entry.id in (approved_id, pending_id, rejected_id, incomplete_id);

    if directory_rows is distinct from jsonb_build_object(
        approved_id, jsonb_build_object('name', 'Directory test shelter', 'city', 'La Paz', 'identity_verified', false),
        pending_id, jsonb_build_object('name', 'Directory test shelter', 'city', 'La Paz', 'identity_verified', false)
    ) then
        raise exception 'Unexpected shelter directory response';
    end if;

    if exists (
        select 1 from public.shelters
        where id in (approved_id, pending_id, rejected_id)
    ) then
        raise exception 'Adopter can read shelter onboarding records';
    end if;
    perform set_config('request.jwt.claim.sub', representative::text, true);
    update public.shelters set city = ' ' where id = approved_id;
    perform set_config('request.jwt.claim.sub', adopter::text, true);
    assert not exists (select 1 from public.list_approved_shelters() where id = approved_id);
    perform set_config('request.jwt.claim.sub', representative::text, true);
    assert (public.save_shelter_registration(
        'Directory test shelter', '+12025550100', 'Private test address', 'La Paz',
        p_shelter_id => approved_id
    )).status = 'approved';
    perform set_config('request.jwt.claim.sub', adopter::text, true);
    assert exists (select 1 from public.list_approved_shelters() where id = approved_id);

    reset role;
end;
$$;

rollback;

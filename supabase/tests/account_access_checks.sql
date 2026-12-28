-- Run against a local database after applying the migrations.
begin;

do $$
declare
    adopter uuid := gen_random_uuid();
    representative uuid := gen_random_uuid();
    pending_representative uuid := gen_random_uuid();
    rejected_representative uuid := gen_random_uuid();
    admin uuid := gen_random_uuid();
    admin_representative uuid := gen_random_uuid();
    scenario record;
    incomplete_shelter uuid;
    rejected_shelter uuid;
begin
    insert into auth.users (id, email)
    select id, id || '@example.test'
    from unnest(array[
        adopter, representative, pending_representative, rejected_representative,
        admin, admin_representative
    ]) as account(id);

    insert into public.profiles (id)
    values (adopter), (representative), (pending_representative),
           (rejected_representative), (admin), (admin_representative);

    insert into app_private.admin_accounts (user_id)
    values (admin), (admin_representative);

    insert into public.shelters (
        representative_id, name, contact_email, phone, address, city,
        status, reviewed_by, reviewed_at, rejection_reason
    )
    select owner, 'Access test shelter', owner || '@example.test',
        '+12025550100', 'Test address', 'La Paz', status::public.shelter_status,
        case when status <> 'pending' then admin end,
        case when status <> 'pending' then now() end,
        case when status = 'rejected' then 'Test rejection' end
    from (values
        (representative, 'approved'), (pending_representative, 'pending'),
        (rejected_representative, 'rejected'), (admin_representative, 'approved')
    ) as fixture(owner, status);

    update public.profiles
    set first_name = 'QA', first_surname = 'Shelter', phone = '+59171234567',
        birth_date = date '1990-01-01'
    where id in (pending_representative, representative, admin_representative);
    select id into strict rejected_shelter from public.shelters
    where representative_id = rejected_representative;
    insert into storage.objects (bucket_id, name)
    select 'shelter-photos', id::text || '/access-qa.jpg' from public.shelters
    where representative_id in (pending_representative, representative, admin_representative);
    insert into public.shelter_photos (shelter_id, provider, bucket, object_key, sort_order)
    select id, 'supabase', 'shelter-photos', id::text || '/access-qa.jpg', 0 from public.shelters
    where representative_id in (pending_representative, representative, admin_representative);
    insert into public.shelters (representative_id, name, phone, address, city, created_at)
    values (pending_representative, 'Incomplete application', '+59171234567',
        'Test address', 'La Paz', now() + interval '1 second')
    returning id into incomplete_shelter;

    set local role anon;
    begin
        perform public.current_account_access();
        raise exception 'Anonymous access check was allowed';
    exception when insufficient_privilege then null;
    end;
    reset role;

    assert not has_function_privilege('service_role', 'public.current_account_access()', 'EXECUTE');
    assert not has_table_privilege('authenticated', 'app_private.admin_accounts', 'SELECT');

    set local role authenticated;
    for scenario in select * from (values
        ('adopter', adopter, false, false),
        ('approved representative', representative, true, false),
        ('pending representative', pending_representative, true, false),
        ('rejected representative', rejected_representative, false, false),
        ('admin', admin, false, true),
        ('admin and approved representative', admin_representative, true, true)
    ) as scenarios(label, user_id, can_manage_shelters, is_admin)
    loop
        perform set_config('request.jwt.claim.sub', scenario.user_id::text, true);
        assert public.current_account_access() = jsonb_build_object(
            'can_manage_shelters', scenario.can_manage_shelters,
            'incomplete_shelter_id', case when scenario.user_id = rejected_representative then rejected_shelter end,
            'is_admin', scenario.is_admin
        ), 'Unexpected access for ' || scenario.label;
    end loop;
    perform set_config('request.jwt.claim.sub', pending_representative::text, true);
    update public.profiles set birth_date = null where id = pending_representative;
    assert public.current_account_access()->>'incomplete_shelter_id' = incomplete_shelter::text;
    assert not (public.current_account_access()->>'can_manage_shelters')::boolean;
end;
$$;

rollback;

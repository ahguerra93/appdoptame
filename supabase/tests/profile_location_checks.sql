-- Run with the synthetic accounts and shelters from seed_access_test.sql.
begin;

do $$
declare
    applicant uuid := (select id from auth.users where email = 'appdoptame-adopter-a@example.com');
    shelter uuid := (
        select s.id from public.shelters s
        join auth.users u on u.id = s.representative_id
        where u.email = 'appdoptame-shelter-a@example.com' and s.status = 'approved'
        order by s.created_at, s.id limit 1
    );
    pet uuid;
    resumed_pet uuid;
    resumed_request uuid;
    scenario record;
    request_id uuid;
begin
    assert applicant is not null and shelter is not null, 'Missing QA fixtures';
    assert enum_range(null::public.bolivia_department)::text[] = array[
        'beni', 'chuquisaca', 'cochabamba', 'la_paz', 'oruro',
        'pando', 'potosi', 'santa_cruz', 'tarija'
    ], 'Unexpected department values';

    insert into storage.objects (bucket_id, name)
    select 'shelter-photos', id::text || '/profile_location_checks-qa.jpg'
    from unnest(array[shelter]) as ids(id);
    insert into public.shelter_photos (shelter_id, provider, bucket, object_key, sort_order)
    select id, 'supabase', 'shelter-photos', id::text || '/profile_location_checks-qa.jpg', 0
    from unnest(array[shelter]) as ids(id);

    for scenario in select * from (values
        ('city only', 'La Paz', null::public.bolivia_department, false),
        ('department only', '   ', 'la_paz'::public.bolivia_department, false),
        ('omitted', null, null, true),
        ('paired', 'La Paz', 'la_paz'::public.bolivia_department, true)
    ) as inputs(label, city, department, complete)
    loop
        insert into public.pets (shelter_id, name, age_group, sex, size, listing_status)
        values (shelter, 'QA Location ' || scenario.label, 'adult', 'male', 'medium', 'listed')
        returning id into pet;

        set local role authenticated;
        perform set_config('request.jwt.claim.sub', applicant::text, true);
        update public.profiles
        set first_name = 'QA', first_surname = 'Adopter',
            phone = '+59171234567', birth_date = date '1996-02-29', address = 'QA Address',
            city = scenario.city, department = scenario.department
        where id = applicant;
        assert found, 'Expected to update the synthetic profile';

        assert (public.shelter_registration_readiness()->>'profile_completed')::boolean
            is true, 'Shelter contact readiness should ignore personal location';
        assert (public.adoption_request_readiness(p_pet_id => pet)->>'profile_completed')::boolean
            = scenario.complete, 'Unexpected adopter readiness for ' || scenario.label;

        if scenario.complete then
            request_id := (public.submit_adoption_request(pet)).id;
            assert request_id is not null, 'Expected a new application for ' || scenario.label;
            resumed_pet := pet;
            resumed_request := request_id;
        else
            begin
                perform public.submit_adoption_request(pet);
                raise exception 'Unexpected new application for %', scenario.label;
            exception when invalid_parameter_value then
                assert sqlerrm = 'Complete your profile before applying', sqlerrm;
            end;
        end if;
        reset role;
    end loop;

    set local role authenticated;
    update public.profiles set department = null where id = applicant;
    assert (public.shelter_registration_readiness()->>'profile_completed')::boolean;
    assert not (public.adoption_request_readiness(p_pet_id => resumed_pet)->>'profile_completed')::boolean;
    assert (public.ensure_adoption_request(resumed_pet)->>'request_id')::uuid = resumed_request;
end;
$$;

rollback;
select 'passed' as profile_location_checks;

-- Uses the existing QA account and shelter fixtures. Object rows are simulated,
-- with all changes rolled back. Run as a database administrator.
begin;

do $$
declare
    applicant uuid := (select id from auth.users where email = 'appdoptame-adopter-a@example.com');
    reviewer uuid := (select id from auth.users where email = 'appdoptame-shelter-a@example.com');
    other_reviewer uuid := (select id from auth.users where email = 'appdoptame-shelter-b@example.com');
    administrator uuid := (select id from auth.users where email = 'appdoptame-admin@example.com');
    shelter_a uuid := (select id from public.shelters where representative_id = reviewer and status = 'approved'
                       order by created_at, id limit 1);
    shelter_b uuid := (select id from public.shelters where representative_id = other_reviewer and status = 'approved'
                       order by created_at, id limit 1);
    pet_a uuid;
    pet_b uuid;
    application_a uuid;
    application_b uuid;
    attempt uuid;
    rejected_attempt uuid;
    document public.identity_document_type;
    object_path text;
    progress jsonb;
    original_address text;
    submitted_phone constant text := '+59171234567';
    submitted_city constant text := 'Santa Cruz';
begin
    assert applicant is not null and administrator is not null, 'Missing QA accounts';
    assert not has_function_privilege('anon', 'public.start_adoption_identity(uuid)', 'EXECUTE');
    assert not has_function_privilege('anon', 'public.review_adoption_identity(uuid,uuid,boolean,text)', 'EXECUTE');

    -- Exercise adoption request creation and review for a complete pending shelter.
    update public.shelters set status = 'pending', reviewed_by = null, reviewed_at = null
    where id = shelter_a;

    insert into storage.objects (bucket_id, name)
    select 'shelter-photos', id::text || '/adoption_identity_checks-qa.jpg'
    from unnest(array[shelter_a, shelter_b]) as ids(id);
    insert into public.shelter_photos (shelter_id, provider, bucket, object_key, sort_order)
    select id, 'supabase', 'shelter-photos', id::text || '/adoption_identity_checks-qa.jpg', 0
    from unnest(array[shelter_a, shelter_b]) as ids(id);

    insert into public.pets (shelter_id, name, age_group, sex, size, listing_status)
    values (shelter_a, 'QA Request Identity A', 'adult', 'male', 'medium', 'listed') returning id into pet_a;
    insert into public.pets (shelter_id, name, age_group, sex, size, listing_status)
    values (shelter_b, 'QA Request Identity B', 'adult', 'male', 'medium', 'listed') returning id into pet_b;

    set local role authenticated;
    perform set_config('request.jwt.claim.sub', applicant::text, true);
    update public.profiles set phone = submitted_phone, city = submitted_city, department = 'santa_cruz'
    where id = applicant;
    assert (public.adoption_request_readiness(p_pet_id => pet_a)->>'profile_completed')::boolean;
    assert (public.adoption_request_readiness(p_pet_id => pet_a)->>'request_id') is null;
    select address into original_address from public.profiles where id = applicant;
    update public.profiles set address = null where id = applicant;
    progress := public.ensure_adoption_request(pet_a);
    application_a := (progress->>'request_id')::uuid;
    assert application_a is not null;
    assert progress->>'request_status' = 'awaiting_verification';
    assert not (progress->>'profile_completed')::boolean;
    assert public.ensure_adoption_request(pet_a) = progress;
    begin
        perform public.start_adoption_identity(application_a);
        raise exception 'Incomplete profile could start identity verification';
    exception when invalid_parameter_value then null;
    end;
    update public.profiles set address = original_address where id = applicant;
    assert (public.submit_adoption_request(pet_a, true)).home_visit_consented_at is not null;
    assert (public.adoption_request_readiness(p_pet_id => pet_a)->>'request_id') = application_a::text;
    application_b := (public.submit_adoption_request(pet_b)).id;
    assert application_a <> application_b;
    assert (public.submit_adoption_request(pet_a)).id = application_a;
    assert (select status = 'awaiting_verification' and verification_id is null
            from public.adoption_requests where id = application_a);
    perform public.start_adoption_identity(application_b);

    for review_round in 1..2 loop
        perform set_config('request.jwt.claim.sub', applicant::text, true);
        attempt := (public.start_adoption_identity(application_a)).id;
        assert not (public.adoption_request_readiness(application_a)->>'identity_submitted')::boolean;
        assert (public.start_adoption_identity(application_a)).id = attempt;
        if review_round = 2 then
            assert attempt <> rejected_attempt;
        end if;
        begin
            perform public.submit_identity_verification(attempt);
            raise exception 'Submission without both files was accepted';
        exception when invalid_parameter_value then null;
        end;

        foreach document in array enum_range(null::public.identity_document_type) loop
            object_path := applicant::text || '/' || attempt::text || '/' || document::text || '.png';
            insert into storage.objects (bucket_id, name) values ('identity-documents', object_path);
            insert into public.identity_documents (verification_id, document_type, provider, bucket, object_key)
            values (attempt, document, 'supabase', 'identity-documents', object_path);
        end loop;
        perform set_config('request.jwt.claim.sub', reviewer::text, true);
        assert not exists (select 1 from public.shelter_adoption_requests(shelter_a) where request_id = application_a);
        assert not exists (select 1 from storage.objects where bucket_id = 'identity-documents' and name = object_path);

        perform set_config('request.jwt.claim.sub', applicant::text, true);
        assert (public.submit_identity_verification(attempt)).status = 'pending';
        assert (public.adoption_request_readiness(application_a)->>'identity_submitted')::boolean;
        assert not (public.adoption_request_readiness(application_a)->>'identity_verified')::boolean;
        perform set_config('request.jwt.claim.sub', other_reviewer::text, true);
        assert (public.adoption_request_readiness(application_a)->>'request_id') is null;
        assert not exists (select 1 from public.identity_documents where verification_id = attempt);
        assert not exists (select 1 from storage.objects where bucket_id = 'identity-documents' and name = object_path);
        begin
            perform public.review_adoption_identity(application_a, attempt, true);
            raise exception 'Another shelter reviewed the request';
        exception when insufficient_privilege then null;
        end;
        perform set_config('request.jwt.claim.sub', administrator::text, true);
        assert not exists (select 1 from public.identity_documents where verification_id = attempt);
        assert not exists (select 1 from storage.objects where bucket_id = 'identity-documents' and name = object_path);
        begin
            perform public.review_identity_verification(attempt, true);
            raise exception 'Account-level admin review accepted a scoped attempt';
        exception when invalid_parameter_value then null;
        end;

        perform set_config('request.jwt.claim.sub', reviewer::text, true);
        assert exists (select 1 from public.shelter_adoption_requests(shelter_a)
                       where request_id = application_a and status = 'awaiting_verification'
                         and applicant_phone is null and applicant_city is null);
        assert (select count(*) = 2 from public.identity_documents where verification_id = attempt);
        assert exists (select 1 from storage.objects where bucket_id = 'identity-documents' and name = object_path);
        begin
            perform public.accept_adoption(application_a);
            raise exception 'Unverified request was accepted';
        exception when invalid_parameter_value then null;
        end;

        if review_round = 1 then
            rejected_attempt := attempt;
            assert (public.review_adoption_identity(application_a, attempt, false, 'QA retry')).status = 'rejected';
        else
            begin
                perform public.review_adoption_identity(application_a, rejected_attempt, true);
                raise exception 'Superseded attempt was reviewed';
            exception when invalid_parameter_value then null;
            end;
            assert (public.review_adoption_identity(application_a, attempt, true)).status = 'approved';
            assert (public.review_adoption_identity(application_a, attempt, true)).status = 'approved';
            assert exists (select 1 from public.shelter_adoption_requests(shelter_a)
                           where request_id = application_a and status = 'pending'
                             and applicant_phone = submitted_phone and applicant_city = submitted_city);
        end if;
        assert not exists (select 1 from public.identity_documents where verification_id = attempt);
        assert not exists (select 1 from storage.objects where bucket_id = 'identity-documents' and name = object_path);
    end loop;

    perform set_config('request.jwt.claim.sub', applicant::text, true);
    assert (select status = 'pending' and review_due_at is null from public.adoption_requests where id = application_a);
    assert (public.adoption_request_readiness(application_a)->>'identity_verified')::boolean;
    assert not (public.adoption_request_readiness(application_b)->>'identity_verified')::boolean;
    assert (select status = 'awaiting_verification' from public.adoption_requests where id = application_b);
    assert (select count(*) = 1 from public.adoption_status_history where request_id = application_a and to_status = 'pending');
    assert exists (select 1 from public.available_pets where id = pet_a);

    perform set_config('request.jwt.claim.sub', reviewer::text, true);
    delete from public.shelter_photos where shelter_id = shelter_a;
    assert not exists (select 1 from public.shelter_adoption_requests(shelter_a) where request_id = application_a);
    begin
        perform public.accept_adoption(application_a);
        raise exception 'An incomplete shelter could accept an adoption';
    exception when insufficient_privilege then null;
    end;
    perform set_config('request.jwt.claim.sub', applicant::text, true);
    assert not exists (select 1 from public.available_pets where id = pet_a);
    assert (public.adoption_request_readiness(application_a)->>'request_status') = 'pending';
    perform set_config('request.jwt.claim.sub', reviewer::text, true);
    insert into public.shelter_photos (shelter_id, provider, bucket, object_key, sort_order)
    values (shelter_a, 'supabase', 'shelter-photos', shelter_a::text || '/adoption_identity_checks-qa.jpg', 0);
    assert exists (select 1 from public.shelter_adoption_requests(shelter_a) where request_id = application_a);
    assert (public.accept_adoption(application_a)).review_due_at is not null;
    perform public.complete_adoption(application_a);
    perform set_config('request.jwt.claim.sub', applicant::text, true);
    progress := public.ensure_adoption_request(pet_a);
    assert (progress->>'request_id')::uuid = application_a;
    assert progress->>'request_status' = 'completed';
end
$$;

rollback;
select 'passed' as adoption_identity_checks;

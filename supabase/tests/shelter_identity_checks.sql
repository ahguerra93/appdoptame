-- Uses the QA accounts. File rows are simulated and all writes are rolled back.
begin;

do $$
declare
    representative uuid := (select id from auth.users where email = 'appdoptame-shelter-a@example.com');
    other_representative uuid := (select id from auth.users where email = 'appdoptame-shelter-b@example.com');
    new_representative uuid := (select id from auth.users where email = 'appdoptame-adopter-a@example.com');
    administrator uuid := (select id from auth.users where email = 'appdoptame-admin@example.com');
    registration uuid;
    second_registration uuid;
    published_pet uuid;
    legacy_identity uuid;
    standalone_draft uuid;
    attempt uuid;
    rejected_attempt uuid;
    document public.identity_document_type;
    object_path text;
    shelter_photo_path text;
    readiness jsonb;
    saved_shelter public.shelters;
begin
    assert representative is not null and other_representative is not null
        and new_representative is not null and administrator is not null;
    assert not has_function_privilege('anon', 'public.start_shelter_identity(uuid)', 'EXECUTE');
    assert not has_function_privilege('authenticated', 'public.start_identity_verification()', 'EXECUTE');
    assert not has_function_privilege('anon', 'public.shelter_registration_readiness(uuid)', 'EXECUTE');

    assert not has_function_privilege('anon',
        'public.save_shelter_registration(text,text,text,text,text,public.bolivia_department,text,uuid)', 'EXECUTE');

    select id into strict legacy_identity from public.identity_verifications
    where profile_id = representative and adoption_request_id is null and shelter_id is null and status = 'approved';

    insert into public.identity_verifications (profile_id)
    values (representative) returning id into standalone_draft;
    update public.profiles set department = 'santa_cruz' where id = representative;

    insert into public.shelters (representative_id, name, contact_email, phone, address, city)
    values (representative, 'QA Registration Identity A', 'qa-identity-a@example.com', '+12025550101', 'QA Address', 'Santa Cruz')
    returning id into registration;
    insert into public.shelters (representative_id, name, contact_email, phone, address, city, created_at)
    values (representative, 'QA Registration Identity B', 'qa-identity-b@example.com', '+12025550102', 'QA Address', 'Santa Cruz', now() - interval '1 minute')
    returning id into second_registration;

    set local role authenticated;
    perform set_config('request.jwt.claim.sub', gen_random_uuid()::text, true);
    readiness := public.shelter_registration_readiness();
    assert readiness = '{"shelter_id":null,"shelter_status":null,"profile_completed":false,"identity_verified":false,"identity_status":null,"shelter_data_completed":false,"shelter_photos_completed":false,"registration_complete":false,"ready_for_review":false}'::jsonb;
    perform set_config('request.jwt.claim.sub', new_representative::text, true);
    if (public.shelter_registration_readiness()->>'shelter_id') is null then
        saved_shelter := public.save_shelter_registration(
            'QA First Shelter Save', '+59171234567', 'QA Address', 'La Paz'
        );
        assert saved_shelter.id is not null and saved_shelter.status = 'pending';
        assert saved_shelter.representative_id = new_representative and saved_shelter.contact_email is null;
        assert (public.save_shelter_registration(
            'QA First Shelter Save', '+59171234567', 'QA Address', 'La Paz'
        )).id = saved_shelter.id;
    end if;
    perform set_config('request.jwt.claim.sub', representative::text, true);
    saved_shelter := public.save_shelter_registration(
        'QA Registration Identity A', '+12025550101', 'QA Address', 'Santa Cruz',
        p_contact_email => ' ', p_department => 'santa_cruz'
    );
    assert saved_shelter.id = registration and saved_shelter.contact_email is null;
    assert saved_shelter.department = 'santa_cruz';
    assert (public.save_shelter_registration(
        'QA Registration Identity A', '+12025550101', 'QA Address', 'Santa Cruz',
        p_department => 'santa_cruz'
    )).id = registration;
    begin
        perform set_config('request.jwt.claim.sub', other_representative::text, true);
        perform public.save_shelter_registration(
            'QA Unauthorized', '+12025550101', 'QA Address', 'Santa Cruz', p_shelter_id => registration
        );
        raise exception 'Another representative could save this shelter';
    exception when insufficient_privilege then null;
    end;
    perform set_config('request.jwt.claim.sub', representative::text, true);
    readiness := public.shelter_registration_readiness(registration);
    assert readiness = jsonb_build_object(
        'shelter_id', registration, 'shelter_status', 'pending',
        'profile_completed', true, 'identity_verified', false, 'identity_status', null,
        'shelter_data_completed', true, 'shelter_photos_completed', false, 'registration_complete', false, 'ready_for_review', false
    );
    assert public.shelter_registration_readiness() = readiness;
    assert public.shelter_registration_readiness(null) = readiness;
    begin
        perform public.submit_identity_verification(standalone_draft);
        raise exception 'Standalone verification could be submitted';
    exception when invalid_parameter_value then null;
    end;
    begin
        insert into storage.objects (bucket_id, name)
        values ('identity-documents', representative::text || '/' || standalone_draft::text || '/standalone.png');
        raise exception 'Standalone verification accepted a file upload';
    exception when insufficient_privilege then null;
    end;

    perform set_config('request.jwt.claim.sub', administrator::text, true);
    assert not app_private.shelter_can_operate(registration);
    begin
        perform public.review_identity_verification(legacy_identity, true);
        raise exception 'Standalone verification was accepted for review';
    exception when invalid_parameter_value then null;
    end;

    perform set_config('request.jwt.claim.sub', other_representative::text, true);
    assert (public.shelter_registration_readiness(registration)->>'shelter_id') is null;
    assert (public.shelter_registration_readiness()->>'shelter_id') is distinct from registration::text;
    begin
        perform public.start_shelter_identity(registration);
        raise exception 'Another representative could start identity capture';
    exception when insufficient_privilege then null;
    end;

    for review_round in 1..2 loop
        perform set_config('request.jwt.claim.sub', representative::text, true);
        attempt := (public.start_shelter_identity(registration)).id;
        assert (public.start_shelter_identity(registration)).id = attempt;
        if review_round = 2 then
            assert attempt <> rejected_attempt;
        end if;
        begin
            perform public.submit_identity_verification(attempt);
            raise exception 'Submission without both files was accepted';
        exception when invalid_parameter_value then null;
        end;

        foreach document in array enum_range(null::public.identity_document_type) loop
            object_path := representative::text || '/' || attempt::text || '/' || document::text || '.png';
            insert into storage.objects (bucket_id, name) values ('identity-documents', object_path);
            insert into public.identity_documents (verification_id, document_type, provider, bucket, object_key)
            values (attempt, document, 'supabase', 'identity-documents', object_path);
        end loop;

        perform set_config('request.jwt.claim.sub', administrator::text, true);
        assert not exists (select 1 from public.identity_documents where verification_id = attempt);
        assert not exists (select 1 from storage.objects where bucket_id = 'identity-documents' and name = object_path);

        perform set_config('request.jwt.claim.sub', representative::text, true);
        assert (public.submit_identity_verification(attempt)).status = 'pending';
        perform set_config('request.jwt.claim.sub', other_representative::text, true);
        assert not exists (select 1 from public.identity_documents where verification_id = attempt);
        assert not exists (select 1 from storage.objects where bucket_id = 'identity-documents' and name = object_path);
        begin
            perform public.review_identity_verification(attempt, true);
            raise exception 'A non-admin reviewed a shelter identity';
        exception when insufficient_privilege then null;
        end;

        perform set_config('request.jwt.claim.sub', administrator::text, true);
        assert (select count(*) = 2 from public.identity_documents where verification_id = attempt);
        assert exists (select 1 from storage.objects where bucket_id = 'identity-documents' and name = object_path);
        if review_round = 1 then
            rejected_attempt := attempt;
            assert (public.review_identity_verification(attempt, false, 'QA correction')).status = 'rejected';
        else
            assert (public.review_identity_verification(attempt, true)).status = 'approved';
            assert (public.review_identity_verification(attempt, true)).status = 'approved';
        end if;
        assert not exists (select 1 from public.identity_documents where verification_id = attempt);
        assert not exists (select 1 from storage.objects where bucket_id = 'identity-documents' and name = object_path);
    end loop;

    assert (select status = 'pending' from public.shelters where id = registration);
    perform set_config('request.jwt.claim.sub', representative::text, true);
    readiness := public.shelter_registration_readiness(registration);
    assert (readiness->>'identity_verified')::boolean;
    assert not (readiness->>'ready_for_review')::boolean;
    perform set_config('request.jwt.claim.sub', administrator::text, true);
    assert not app_private.shelter_can_operate(registration);

    shelter_photo_path := registration::text || '/qa-shelter-cover.png';
    perform set_config('request.jwt.claim.sub', other_representative::text, true);
    begin
        insert into storage.objects (bucket_id, name) values ('shelter-photos', shelter_photo_path);
        raise exception 'Another representative could upload a shelter photo';
    exception when insufficient_privilege then null;
    end;
    perform set_config('request.jwt.claim.sub', representative::text, true);
    begin
        insert into public.shelter_photos (shelter_id, provider, bucket, object_key, sort_order)
        values (registration, 'supabase', 'shelter-photos', shelter_photo_path, 0);
        raise exception 'Photo metadata could be registered without a file';
    exception when insufficient_privilege then null;
    end;
    insert into storage.objects (bucket_id, name) values ('shelter-photos', shelter_photo_path);
    assert not (public.shelter_registration_readiness(registration)->>'shelter_photos_completed')::boolean;
    begin
        insert into public.shelter_photos (shelter_id, provider, bucket, object_key, sort_order)
        values (registration, 'supabase', 'shelter-photos', shelter_photo_path, 5);
        raise exception 'Out-of-range photo position accepted';
    exception when check_violation then null;
    end;
    insert into public.shelter_photos (shelter_id, provider, bucket, object_key, sort_order)
    values (registration, 'supabase', 'shelter-photos', shelter_photo_path, 0);
    assert (public.shelter_registration_readiness(registration)->>'ready_for_review')::boolean;
    perform set_config('request.jwt.claim.sub', other_representative::text, true);
    assert exists (select 1 from public.shelter_photos where shelter_id = registration);
    assert exists (select 1 from storage.objects where bucket_id = 'shelter-photos' and name = shelter_photo_path);
    perform set_config('request.jwt.claim.sub', administrator::text, true);
    assert exists (select 1 from public.shelter_photos where shelter_id = registration);
    assert exists (select 1 from storage.objects where bucket_id = 'shelter-photos' and name = shelter_photo_path);

    perform set_config('request.jwt.claim.sub', representative::text, true);
    assert not (public.shelter_registration_readiness(second_registration)->>'identity_verified')::boolean;
    assert not (public.shelter_registration_readiness(second_registration)->>'ready_for_review')::boolean;
    update public.shelters set city = ' ' where id = registration;
    readiness := public.shelter_registration_readiness(registration);
    assert not (readiness->>'shelter_data_completed')::boolean;
    assert not (readiness->>'ready_for_review')::boolean;
    update public.shelters set city = 'Santa Cruz' where id = registration;
    update public.profiles set address = null, city = null, department = null
    where id = representative;
    readiness := public.shelter_registration_readiness(registration);
    assert (readiness->>'profile_completed')::boolean;
    assert (readiness->>'ready_for_review')::boolean;

    perform set_config('request.jwt.claim.sub', administrator::text, true);
    assert not app_private.shelter_can_operate(second_registration);
    assert app_private.shelter_can_operate(registration);
    assert not has_function_privilege('authenticated', 'public.review_shelter(uuid,boolean,text)', 'execute');
    assert not has_function_privilege('authenticated', 'public.reject_shelter(uuid,text,boolean)', 'execute');
    perform set_config('request.jwt.claim.sub', other_representative::text, true);
    assert exists (select 1 from public.shelter_photos where shelter_id = registration);
    assert exists (select 1 from storage.objects where bucket_id = 'shelter-photos' and name = shelter_photo_path);
    delete from public.shelter_photos where shelter_id = registration;
    assert not found;
    perform set_config('request.jwt.claim.sub', representative::text, true);
    delete from public.shelter_photos where shelter_id = registration;
    assert not (public.shelter_registration_readiness(registration)->>'ready_for_review')::boolean;
    assert not app_private.shelter_can_operate(registration);
    begin
        insert into public.pets (shelter_id, name, age_group, sex, size)
        values (second_registration, 'QA Pending Shelter Pet', 'adult', 'female', 'medium');
        raise exception 'An incomplete shelter can create pets';
    exception when insufficient_privilege then null;
    end;
    -- Complete a second shelter and submit identity while the registration is pending.
    shelter_photo_path := second_registration::text || '/qa-shelter-cover.png';
    insert into storage.objects (bucket_id, name) values ('shelter-photos', shelter_photo_path);
    insert into public.shelter_photos (shelter_id, provider, bucket, object_key, sort_order)
    values (second_registration, 'supabase', 'shelter-photos', shelter_photo_path, 0);
    assert (public.shelter_registration_readiness(second_registration)->>'ready_for_review')::boolean;
    assert not (public.shelter_registration_readiness(second_registration)->>'identity_verified')::boolean;

    attempt := (public.start_shelter_identity(second_registration)).id;
    foreach document in array enum_range(null::public.identity_document_type) loop
        object_path := representative::text || '/' || attempt::text || '/' || document::text || '.png';
        insert into storage.objects (bucket_id, name) values ('identity-documents', object_path);
        insert into public.identity_documents (verification_id, document_type, provider, bucket, object_key)
        values (attempt, document, 'supabase', 'identity-documents', object_path);
    end loop;
    assert (public.submit_identity_verification(attempt)).status = 'pending';

    perform set_config('request.jwt.claim.sub', administrator::text, true);
    assert (select public.registration_ready(s) from public.shelters s where s.id = second_registration);
    perform set_config('request.jwt.claim.sub', representative::text, true);
    update public.profiles set birth_date = null where id = representative;
    perform set_config('request.jwt.claim.sub', administrator::text, true);
    assert not app_private.shelter_can_operate(second_registration);
    perform set_config('request.jwt.claim.sub', representative::text, true);
    update public.profiles set birth_date = date '1988-01-01' where id = representative;
    perform set_config('request.jwt.claim.sub', administrator::text, true);
    assert app_private.shelter_can_operate(second_registration);
    assert (select public.shelter_identity_in_review(s) from public.shelters s where s.id = second_registration);

    perform set_config('request.jwt.claim.sub', representative::text, true);
    insert into public.pets (shelter_id, name, age_group, sex, size)
    values (second_registration, 'QA Approved Shelter Pet', 'adult', 'female', 'medium')
    returning id into published_pet;
    assert (public.set_pet_publication(published_pet, true)).listing_status = 'listed';

    perform set_config('request.jwt.claim.sub', other_representative::text, true);
    assert (select not identity_verified from public.list_approved_shelters() where id = second_registration);
    assert not exists (select 1 from public.identity_documents where verification_id = attempt);

    perform set_config('request.jwt.claim.sub', administrator::text, true);
    assert (select count(*) = 2 from public.identity_documents where verification_id = attempt);
    assert (public.review_identity_verification(attempt, false, 'QA retry after approval')).status = 'rejected';
    assert (select status = 'pending' from public.shelters where id = second_registration);

    perform set_config('request.jwt.claim.sub', representative::text, true);
    assert (public.shelter_registration_readiness(second_registration)->>'identity_status') = 'rejected';
    rejected_attempt := attempt;
    attempt := (public.start_shelter_identity(second_registration)).id;
    assert attempt <> rejected_attempt;
    foreach document in array enum_range(null::public.identity_document_type) loop
        object_path := representative::text || '/' || attempt::text || '/' || document::text || '.png';
        insert into storage.objects (bucket_id, name) values ('identity-documents', object_path);
        insert into public.identity_documents (verification_id, document_type, provider, bucket, object_key)
        values (attempt, document, 'supabase', 'identity-documents', object_path);
    end loop;
    assert (public.submit_identity_verification(attempt)).status = 'pending';

    perform set_config('request.jwt.claim.sub', administrator::text, true);
    assert (public.review_identity_verification(attempt, true)).status = 'approved';
    perform set_config('request.jwt.claim.sub', other_representative::text, true);
    assert (select identity_verified from public.list_approved_shelters() where id = second_registration);
    assert exists (select 1 from public.available_pets where id = published_pet);
    perform set_config('request.jwt.claim.sub', representative::text, true);
    delete from public.shelter_photos where shelter_id = second_registration;
    assert not app_private.manages_shelter(second_registration);
    begin
        perform public.set_pet_publication(published_pet, false);
        raise exception 'An incomplete shelter could change publication';
    exception when insufficient_privilege then null;
    end;
    perform set_config('request.jwt.claim.sub', other_representative::text, true);
    assert not exists (select 1 from public.available_pets where id = published_pet);
    assert not exists (select 1 from public.list_approved_shelters() where id = second_registration);
    perform set_config('request.jwt.claim.sub', representative::text, true);
    insert into public.shelter_photos (shelter_id, provider, bucket, object_key, sort_order)
    values (second_registration, 'supabase', 'shelter-photos', shelter_photo_path, 0);
    assert (select listing_status = 'listed' from public.pets where id = published_pet);
    perform set_config('request.jwt.claim.sub', other_representative::text, true);
    assert exists (select 1 from public.available_pets where id = published_pet);
    perform set_config('request.jwt.claim.sub', representative::text, true);
    readiness := public.shelter_registration_readiness();
    assert (readiness->>'shelter_id') = registration::text;
    assert (readiness->>'shelter_status') = 'pending';
    assert (public.managed_shelter_registration_readiness()->>'shelter_id') = second_registration::text;
end
$$;

rollback;
select 'passed' as shelter_identity_checks;

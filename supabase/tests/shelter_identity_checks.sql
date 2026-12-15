-- Uses the QA accounts. File rows are simulated and all writes are rolled back.
begin;

do $$
declare
    representative uuid := (select id from auth.users where email = 'appdoptame-shelter-a@example.com');
    other_representative uuid := (select id from auth.users where email = 'appdoptame-shelter-b@example.com');
    administrator uuid := (select id from auth.users where email = 'appdoptame-admin@example.com');
    registration uuid;
    second_registration uuid;
    legacy_identity uuid;
    standalone_draft uuid;
    attempt uuid;
    rejected_attempt uuid;
    document public.identity_document_type;
    object_path text;
begin
    assert representative is not null and other_representative is not null and administrator is not null;
    assert not has_function_privilege('anon', 'public.start_shelter_identity(uuid)', 'EXECUTE');
    assert not has_function_privilege('authenticated', 'public.start_identity_verification()', 'EXECUTE');

    select id into strict legacy_identity from public.identity_verifications
    where profile_id = representative and adoption_request_id is null and shelter_id is null and status = 'approved';

    insert into public.identity_verifications (profile_id)
    values (representative) returning id into standalone_draft;

    insert into public.shelters (representative_id, name, contact_email, phone, address, city)
    values (representative, 'QA Registration Identity A', 'qa-identity-a@example.com', '+12025550101', 'QA Address', 'Santa Cruz')
    returning id into registration;
    insert into public.shelters (representative_id, name, contact_email, phone, address, city)
    values (representative, 'QA Registration Identity B', 'qa-identity-b@example.com', '+12025550102', 'QA Address', 'Santa Cruz')
    returning id into second_registration;

    set local role authenticated;
    perform set_config('request.jwt.claim.sub', representative::text, true);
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
    begin
        perform public.review_shelter(registration, true);
        raise exception 'Legacy identity let a new registration bypass review';
    exception when invalid_parameter_value then null;
    end;
    begin
        perform public.review_identity_verification(legacy_identity, true);
        raise exception 'Standalone verification was accepted for review';
    exception when invalid_parameter_value then null;
    end;

    perform set_config('request.jwt.claim.sub', other_representative::text, true);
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
    begin
        perform public.review_shelter(second_registration, true);
        raise exception 'Identity approved for another registration was reused';
    exception when invalid_parameter_value then null;
    end;
    assert (public.review_shelter(registration, true)).status = 'approved';
    assert (public.review_shelter(registration, true)).status = 'approved';
end
$$;

rollback;
select 'passed' as shelter_identity_checks;

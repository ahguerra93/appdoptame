-- Run against a local database with seed_access_test.sql fixtures.
-- Storage rows are simulated inside a rolled-back transaction; this does not upload files.
begin;

do $$
declare
    adopter_a uuid := (select id from auth.users where email = 'appdoptame-adopter-a@example.com');
    adopter_b uuid := (select id from auth.users where email = 'appdoptame-adopter-b@example.com');
    shelter_rep_a uuid := (select id from auth.users where email = 'appdoptame-shelter-a@example.com');
    shelter_rep_b uuid := (select id from auth.users where email = 'appdoptame-shelter-b@example.com');
    admin_id uuid := (select id from auth.users where email = 'appdoptame-admin@example.com');
    pet_a uuid := (select id from public.pets where name = 'QA Bimba');
    pet_b uuid := (select id from public.pets where name = 'QA Coco');
    draft_pet uuid := (select id from public.pets where name = 'QA Luna');
    shelter_id uuid := (select id from public.shelters where representative_id = shelter_rep_a);
    verification_id uuid;
    replacement_id uuid;
    application_a uuid;
    application_b uuid;
    application_c uuid;
    new_shelter uuid;
    current_attempt public.identity_verifications;
    current_request public.adoption_requests;
    current_shelter public.shelters;
    current_pet public.pets;
    document public.identity_document_type;
    object_path text;
    expected_fields int;
begin
    select id into application_a from public.adoption_requests where pet_id = pet_a and applicant_id = adopter_a;
    select id into application_b from public.adoption_requests where pet_id = pet_a and applicant_id = adopter_b;
    assert not has_function_privilege('anon', 'public.start_identity_verification()', 'EXECUTE');

    set local role authenticated;
    perform set_config('request.jwt.claim.sub', adopter_a::text, true);
    current_attempt := public.start_identity_verification();
    assert current_attempt.status = 'approved';
    current_request := public.submit_adoption_request(pet_a);
    assert current_request.id = application_a;

    perform set_config('request.jwt.claim.sub', adopter_b::text, true);
    current_attempt := public.start_identity_verification();
    verification_id := current_attempt.id;
    assert current_attempt.status = 'draft';
    assert (public.start_identity_verification()).id = verification_id;
    begin
        perform public.submit_identity_verification(verification_id);
        raise exception 'Missing images accepted';
    exception when invalid_parameter_value then null;
    end;
    begin
        perform public.review_identity_verification(verification_id, true);
        raise exception 'Non-admin review accepted';
    exception when insufficient_privilege then null;
    end;

    reset role;
    foreach document in array enum_range(null::public.identity_document_type)
    loop
        object_path := adopter_b::text || '/' || verification_id::text || '/' || document::text || '.png';
        insert into storage.objects (bucket_id, name) values ('identity-documents', object_path);
        insert into public.identity_documents (verification_id, document_type, provider, bucket, object_key)
        values (verification_id, document, 'supabase', 'identity-documents', object_path);
    end loop;

    set local role authenticated;
    perform set_config('request.jwt.claim.sub', adopter_b::text, true);
    current_attempt := public.submit_identity_verification(verification_id);
    assert current_attempt.status = 'pending';
    assert (public.submit_identity_verification(verification_id)).submitted_at = current_attempt.submitted_at;
    delete from public.identity_documents where identity_documents.verification_id = current_attempt.id;
    assert not found;

    perform set_config('request.jwt.claim.sub', admin_id::text, true);
    begin
        perform public.review_identity_verification(verification_id, false);
        raise exception 'Missing rejection reason accepted';
    exception when invalid_parameter_value then null;
    end;
    current_attempt := public.review_identity_verification(verification_id, false, 'QA retry');
    assert current_attempt.status = 'rejected';

    perform set_config('request.jwt.claim.sub', adopter_b::text, true);
    replacement_id := (public.start_identity_verification()).id;
    assert replacement_id <> verification_id;

    reset role;
    foreach document in array enum_range(null::public.identity_document_type)
    loop
        object_path := adopter_b::text || '/' || replacement_id::text || '/' || document::text || '.png';
        insert into storage.objects (bucket_id, name) values ('identity-documents', object_path);
        insert into public.identity_documents (verification_id, document_type, provider, bucket, object_key)
        values (replacement_id, document, 'supabase', 'identity-documents', object_path);
    end loop;

    set local role authenticated;
    perform set_config('request.jwt.claim.sub', adopter_b::text, true);
    perform public.submit_identity_verification(replacement_id);
    perform set_config('request.jwt.claim.sub', admin_id::text, true);
    current_attempt := public.review_identity_verification(replacement_id, true);
    assert current_attempt.status = 'approved';
    assert (public.review_identity_verification(replacement_id, true)).reviewed_at = current_attempt.reviewed_at;

    perform set_config('request.jwt.claim.sub', adopter_b::text, true);
    assert (select status = 'pending' from public.adoption_requests where id = application_b);
    assert (select adoption_requests.verification_id = replacement_id from public.adoption_requests where id = application_b);
    assert (public.start_identity_verification()).id = replacement_id;

    reset role;
    insert into public.shelters (representative_id, name, contact_email, phone, address, city)
    values (adopter_b, 'QA Review Shelter', 'qa-review@example.com', '+12025550102', 'Test address', 'La Paz')
    returning id into new_shelter;

    set local role authenticated;
    perform set_config('request.jwt.claim.sub', admin_id::text, true);
    current_shelter := public.review_shelter(new_shelter, false, 'QA retry');
    assert current_shelter.status = 'rejected';
    perform set_config('request.jwt.claim.sub', adopter_b::text, true);
    assert (public.resubmit_shelter(new_shelter)).status = 'pending';
    perform set_config('request.jwt.claim.sub', admin_id::text, true);
    assert (public.review_shelter(new_shelter, true)).status = 'approved';

    perform set_config('request.jwt.claim.sub', shelter_rep_a::text, true);
    assert (select good_with_people is null from public.pets where id = pet_a);
    insert into public.pets (shelter_id, name, age_group, sex, size, good_with_people)
    values (shelter_id, 'QA Sociability Draft', 'adult', 'male', 'medium', false)
    returning * into current_pet;
    assert current_pet.good_with_people is false;

    update public.pets set good_with_people = false
    where id = pet_a returning * into current_pet;
    assert found and current_pet.good_with_people is false;

    update public.pets set good_with_people = null
    where id = pet_a returning * into current_pet;
    assert found and current_pet.good_with_people is null;

    perform set_config('request.jwt.claim.sub', shelter_rep_b::text, true);
    update public.pets set good_with_people = true where id = pet_a;
    assert not found, 'Another shelter can edit sociability';
    begin
        insert into public.pets (shelter_id, name, age_group, sex, size, good_with_people)
        values (shelter_id, 'QA Unauthorized Draft', 'adult', 'male', 'medium', true);
        raise exception 'Sociability draft accepted for another shelter';
    exception when insufficient_privilege then null;
    end;

    perform set_config('request.jwt.claim.sub', shelter_rep_a::text, true);
    current_pet := public.set_pet_publication(draft_pet, true);
    assert current_pet.listing_status = 'listed';
    assert (public.set_pet_publication(draft_pet, false)).listing_status = 'archived';
    assert (public.set_pet_publication(draft_pet, true)).listing_status = 'listed';
    current_request := public.accept_adoption(application_a);
    assert current_request.status = 'in_progress';
    assert current_request.review_due_at - current_request.approved_at = interval '336 hours';
    assert (public.accept_adoption(application_a)).approved_at = current_request.approved_at;
    assert not exists (select 1 from public.available_pets where id = pet_a);
    begin
        perform public.accept_adoption(application_b);
        raise exception 'Second accepted request allowed';
    exception when invalid_parameter_value then null;
    end;
    begin
        perform public.set_pet_publication(pet_a, false);
        raise exception 'Reserved pet unpublished';
    exception when invalid_parameter_value then null;
    end;

    perform set_config('request.jwt.claim.sub', shelter_rep_b::text, true);
    begin
        perform public.accept_adoption(application_b);
        raise exception 'Cross-shelter acceptance allowed';
    exception when insufficient_privilege then null;
    end;
    begin
        perform public.submit_adoption_request(pet_a);
        raise exception 'Application to reserved pet accepted';
    exception when invalid_parameter_value then null;
    end;
    perform set_config('request.jwt.claim.sub', shelter_rep_a::text, true);
    assert (public.cancel_adoption(application_a)).status = 'cancelled';
    assert exists (select 1 from public.available_pets where id = pet_a);

    perform set_config('request.jwt.claim.sub', shelter_rep_b::text, true);
    current_request := public.submit_adoption_request(pet_a);
    application_c := current_request.id;
    assert current_request.status = 'pending';
    perform set_config('request.jwt.claim.sub', shelter_rep_a::text, true);
    assert (public.accept_adoption(application_b)).status = 'in_progress';
    assert (public.complete_adoption(application_b)).status = 'completed';
    assert (public.complete_adoption(application_b)).status = 'completed';
    assert not exists (select 1 from public.available_pets where id = pet_a);

    perform set_config('request.jwt.claim.sub', shelter_rep_b::text, true);
    assert (select status = 'closed_unavailable' from public.adoption_requests where id = application_c);
    assert (select listing_status = 'adopted' from public.pets where id = pet_a);

    reset role;
    assert (select count(*) = 1 from public.adoption_status_history where request_id = application_b and to_status = 'completed');
    assert (select count(*) = 1 from public.adoption_status_history where request_id = application_c and to_status = 'closed_unavailable');
    assert (select count(*) > 0 from public.notifications where profile_id = adopter_b and event_type = 'identity_reviewed');
    raise notice 'All identity, shelter, publication, adoption and permission checks passed.';
end;
$$;

rollback;

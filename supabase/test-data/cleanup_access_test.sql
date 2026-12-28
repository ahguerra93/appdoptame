-- Development-only cleanup of the five Auth users from seed_access_test.sql.
-- Remove QA files via the Storage API or dashboard before running.
do $$
declare
    qa_users uuid[];
    qa_shelters uuid[];
    qa_pets uuid[];
    qa_requests uuid[];
begin
    select array_agg(id) into qa_users
    from auth.users
    where email in (
        'appdoptame-adopter-a@example.com',
        'appdoptame-adopter-b@example.com',
        'appdoptame-shelter-a@example.com',
        'appdoptame-shelter-b@example.com',
        'appdoptame-admin@example.com'
    );

    if coalesce(cardinality(qa_users), 0) <> 5 then
        raise exception 'Expected the five QA Auth accounts before cleanup.';
    end if;

    if (select count(*) from public.profiles
        where id = any(qa_users) and first_name like 'QA %') <> 5 then
        raise exception 'QA profile check failed.';
    end if;

    if (select count(*) from public.shelters where representative_id = any(qa_users)
        and name in ('QA Shelter A', 'QA Shelter B')) <> 2 then
        raise exception 'Original QA shelters are missing.';
    end if;

    select array_agg(id) into qa_shelters
    from public.shelters
    where representative_id = any(qa_users)
      and (name in ('QA Shelter A', 'QA Shelter B')
           or (name = 'QA Workflow Shelter' and contact_email = 'qa-workflow-shelter@example.com'));

    select array_agg(id) into qa_pets
    from public.pets
    where shelter_id = any(qa_shelters)
      and (name in ('QA Bimba', 'QA Coco', 'QA Luna', 'QA Yali')
           or ((name = 'QA Workflow Pet' or name ~ '^QA Workflow Pet Retry [0-9a-f]{12}$')
               and description = 'Dedicated synthetic adoption workflow fixture'));

    if (select count(*) from public.pets where id = any(qa_pets)
        and name in ('QA Bimba', 'QA Coco', 'QA Luna', 'QA Yali')) <> 4 then
        raise exception 'Original QA pets are missing.';
    end if;

    select array_agg(id) into qa_requests
    from public.adoption_requests
    where applicant_id = any(qa_users) and pet_id = any(qa_pets);

    if coalesce(cardinality(qa_shelters), 0) not between 2 and 3
       or coalesce(cardinality(qa_pets), 0) < 4
       or coalesce(cardinality(qa_requests), 0) < 3 then
        raise exception 'QA shelter, pet, or adoption request check failed.';
    end if;

    if exists (
        select 1 from storage.objects
        where split_part(name, '/', 1) = any(qa_users::text[])
           or split_part(name, '/', 1) = any(qa_pets::text[])
           or owner_id = any(qa_users::text[])
    ) then
        raise exception 'Remove the remaining QA objects through Storage before cleanup.';
    end if;

    if exists (
        select 1 from public.favorites
        where pet_id = any(qa_pets) and not (profile_id = any(qa_users))
    ) or exists (
        select 1 from public.pet_photos where pet_id = any(qa_pets)
    ) then
        raise exception 'Unexpected dependent data found. Inspect before cleanup.';
    end if;

    delete from public.adoption_status_history where request_id = any(qa_requests);
    update public.adoption_requests set verification_id = null, status = 'awaiting_verification',
        approved_at = null, review_due_at = null, closed_at = null
    where id = any(qa_requests) and exists (
        select 1 from public.identity_verifications v where v.adoption_request_id = adoption_requests.id
    );
    delete from public.identity_verifications where adoption_request_id = any(qa_requests);
    delete from public.adoption_requests where id = any(qa_requests);
    delete from public.identity_verifications where profile_id = any(qa_users);
    delete from public.pets where id = any(qa_pets);
    delete from public.shelters where id = any(qa_shelters);

    -- Profiles, favorites, notifications, push devices, admin membership and Auth
    -- session data have cascading foreign keys from these accounts.
    delete from auth.users where id = any(qa_users);
end;
$$;

-- Development-only access test fixtures. Run after creating the five confirmed
-- Auth users. Keep this file outside migrations so it is never deployed to prod.
do $$
declare
    adopter_a uuid;
    adopter_b uuid;
    representative_a uuid;
    representative_b uuid;
    admin_user uuid;
    shelter_a uuid;
    shelter_b uuid;
    listed_a uuid;
    listed_b uuid;
    verified_a uuid;
    request_a uuid;
    request_b uuid;
    unverified_request uuid;
begin
    select id into strict adopter_a from auth.users
    where email = 'appdoptame-adopter-a@example.com' and email_confirmed_at is not null;
    select id into strict adopter_b from auth.users
    where email = 'appdoptame-adopter-b@example.com' and email_confirmed_at is not null;
    select id into strict representative_a from auth.users
    where email = 'appdoptame-shelter-a@example.com' and email_confirmed_at is not null;
    select id into strict representative_b from auth.users
    where email = 'appdoptame-shelter-b@example.com' and email_confirmed_at is not null;
    select id into strict admin_user from auth.users
    where email = 'appdoptame-admin@example.com' and email_confirmed_at is not null;

    if exists (
        select 1 from public.profiles
        where id in (adopter_a, adopter_b, representative_a, representative_b, admin_user)
    ) or exists (
        select 1 from app_private.admin_accounts
        where user_id in (adopter_a, adopter_b, representative_a, representative_b, admin_user)
    ) then
        raise exception 'Access test accounts already have application data. Inspect existing fixtures before seeding.';
    end if;

    insert into public.profiles (
        id, first_name, first_surname, phone, birth_date, address, city, department
    ) values
        (adopter_a, 'QA Ana', 'Adopter', '+12025550101', '1990-01-01', 'Test address A', 'Santa Cruz', 'santa_cruz'),
        (adopter_b, 'QA Luis', 'Adopter', '+12025550102', '1992-01-01', 'Test address B', 'La Paz', 'la_paz'),
        (representative_a, 'QA Elena', 'Shelter', '+12025550103', '1988-01-01', 'Test address C', 'Santa Cruz', 'santa_cruz'),
        (representative_b, 'QA Mateo', 'Shelter', '+12025550104', '1989-01-01', 'Test address D', 'La Paz', 'la_paz'),
        (admin_user, 'QA Alex', 'Admin', '+12025550105', '1985-01-01', 'Test address E', 'Santa Cruz', 'santa_cruz');

    insert into app_private.admin_accounts (user_id) values (admin_user);

    -- Preapproved fixtures allow access tests before approval RPCs exist.
    insert into public.identity_verifications (profile_id, status, submitted_at, reviewed_by, reviewed_at)
    values (adopter_a, 'approved', now(), admin_user, now())
    returning id into verified_a;

    insert into public.identity_verifications (profile_id, status, submitted_at, reviewed_by, reviewed_at)
    values
        (representative_a, 'approved', now(), admin_user, now()),
        (representative_b, 'approved', now(), admin_user, now());

    -- Adopter B will upload real synthetic image files during the Storage test.
    insert into public.identity_verifications (profile_id) values (adopter_b);

    insert into public.shelters (
        representative_id, name, contact_email, phone, address, city, status, reviewed_by, reviewed_at
    ) values (
        representative_a, 'QA Shelter A', 'appdoptame-shelter-a@example.com',
        '+12025550103', 'Test shelter address A', 'Santa Cruz', 'approved', admin_user, now()
    ) returning id into shelter_a;

    insert into public.shelters (
        representative_id, name, contact_email, phone, address, city, status, reviewed_by, reviewed_at
    ) values (
        representative_b, 'QA Shelter B', 'appdoptame-shelter-b@example.com',
        '+12025550104', 'Test shelter address B', 'La Paz', 'approved', admin_user, now()
    ) returning id into shelter_b;

    insert into public.pets (
        shelter_id, name, description, age_group, sex, size, listing_status,
        housing, energy, good_with_children, good_with_other_pets, sterilized, published_at
    ) values (
        shelter_a, 'QA Bimba', 'Synthetic listed pet A', 'adult', 'female', 'medium',
        'listed', 'both', 'medium', true, true, true, now()
    ) returning id into listed_a;

    insert into public.pets (
        shelter_id, name, description, age_group, sex, size, listing_status,
        housing, energy, published_at
    ) values (
        shelter_b, 'QA Coco', 'Synthetic listed pet B', 'young', 'male', 'small',
        'listed', 'apartment', 'high', now()
    ) returning id into listed_b;

    insert into public.pets (shelter_id, name, description, age_group, sex, size)
    values
        (shelter_a, 'QA Luna', 'Synthetic draft pet A', 'senior', 'female', 'medium'),
        (shelter_b, 'QA Yali', 'Synthetic draft pet B', 'adult', 'male', 'large');

    insert into public.favorites (profile_id, pet_id)
    values (adopter_a, listed_a), (adopter_b, listed_b);

    insert into public.adoption_requests (pet_id, applicant_id, verification_id, status)
    values (listed_a, adopter_a, verified_a, 'pending')
    returning id into request_a;

    insert into public.adoption_requests (pet_id, applicant_id, verification_id, status)
    values (listed_b, adopter_a, verified_a, 'pending')
    returning id into request_b;

    insert into public.adoption_requests (pet_id, applicant_id)
    values (listed_a, adopter_b)
    returning id into unverified_request;

    insert into public.adoption_status_history (request_id, to_status, changed_by)
    values
        (request_a, 'pending', adopter_a),
        (request_b, 'pending', adopter_a),
        (unverified_request, 'awaiting_verification', adopter_b);

    insert into public.notifications (profile_id, event_type, data)
    values
        (adopter_a, 'qa_access_test', jsonb_build_object('message', 'Synthetic notice A')),
        (adopter_b, 'qa_access_test', jsonb_build_object('message', 'Synthetic notice B'));
end;
$$;

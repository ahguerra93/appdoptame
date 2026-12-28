-- Shelter contact details do not require personal location data.
create or replace function app_private.shelter_contact_complete(p public.profiles)
returns boolean language sql immutable security invoker set search_path = ''
as $$
    select nullif(btrim(p.first_name), '') is not null
        and nullif(btrim(p.first_surname), '') is not null
        and p.phone is not null
        and p.birth_date is not null;
$$;

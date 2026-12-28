-- A complete registration confers the same privileges in both operating statuses.
create function app_private.shelter_can_operate(p_shelter_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
    select (select auth.uid()) is not null and exists (
        select 1
        from public.shelters s
        join public.profiles p on p.id = s.representative_id
        where s.id = p_shelter_id and s.status in ('pending', 'approved')
          and app_private.shelter_data_complete(s)
          and app_private.shelter_contact_complete(p)
          and app_private.shelter_has_photo(s.id)
    );
$$;

-- Existing catalog, publication and Storage policies use this helper.
create or replace function app_private.shelter_is_approved(shelter uuid)
returns boolean language sql stable security invoker set search_path = ''
as $$ select app_private.shelter_can_operate(shelter); $$;

create or replace function app_private.manages_shelter(shelter uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
    select exists (
        select 1 from public.shelters s
        where s.id = shelter and s.representative_id = (select auth.uid())
          and app_private.shelter_can_operate(s.id)
    );
$$;

create function public.can_operate(public.shelters)
returns boolean language sql stable security invoker set search_path = ''
as $$ select app_private.shelter_can_operate($1.id); $$;

revoke execute on function app_private.shelter_can_operate(uuid),
    public.can_operate(public.shelters) from public, anon, authenticated;
grant execute on function app_private.shelter_can_operate(uuid),
    public.can_operate(public.shelters) to authenticated, service_role;

create or replace function app_private.shelter_identity_verified(p_shelter_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
    select (select auth.uid()) is not null and exists (
        select 1 from public.shelters s
        join public.identity_verifications v on v.shelter_id = s.id and v.profile_id = s.representative_id
        where s.id = p_shelter_id and v.status = 'approved'
          and (app_private.shelter_can_operate(s.id) or s.representative_id = (select auth.uid()) or (select app_private.is_admin()))
    );
$$;

create or replace function app_private.list_approved_shelters()
returns table (id uuid, name text, city text, identity_verified boolean)
language sql stable security definer set search_path = ''
as $$
    select s.id, s.name, s.city, app_private.shelter_identity_verified(s.id)
    from public.shelters s
    where app_private.shelter_can_operate(s.id);
$$;

create or replace function public.shelter_registration_readiness(p_shelter_id uuid default null)
returns jsonb
language sql stable security invoker
set search_path = ''
as $$
    with registration as (
        select s.*
        from public.shelters s
        where representative_id = (select auth.uid())
          and (p_shelter_id is null or id = p_shelter_id)
        order by (status = 'pending') desc, created_at desc, id desc
        limit 1
    ), identity_attempt as (
        select v.status
        from public.identity_verifications v
        join registration r on v.shelter_id = r.id and v.profile_id = r.representative_id
        order by (v.status <> 'rejected') desc, v.created_at desc, v.id desc
        limit 1
    ), steps as (
        select
            exists (
                select 1 from public.profiles p
                where p.id = (select auth.uid()) and app_private.shelter_contact_complete(p)
            ) as profile_completed,
            exists (select 1 from registration r where app_private.shelter_data_complete(r))
                as shelter_data_completed,
            exists (select 1 from registration r where app_private.shelter_has_photo(r.id))
                as shelter_photos_completed,
            exists (select 1 from registration r where app_private.shelter_can_operate(r.id))
                as registration_complete
    )
    select jsonb_build_object(
        'shelter_id', (select id from registration),
        'shelter_status', (select status from registration),
        'profile_completed', profile_completed,
        'identity_verified', exists (select 1 from identity_attempt where status = 'approved'),
        'identity_status', (select status from identity_attempt),
        'shelter_data_completed', shelter_data_completed,
        'shelter_photos_completed', shelter_photos_completed,
        'registration_complete', registration_complete,
        'ready_for_review', registration_complete
    )
    from steps;
$$;

create function public.managed_shelter_registration_readiness()
returns jsonb language sql stable security invoker set search_path = ''
as $$
    select public.shelter_registration_readiness(s.id)
    from public.shelters s
    where s.representative_id = (select auth.uid()) and app_private.shelter_can_operate(s.id)
    order by s.created_at, s.id
    limit 1;
$$;

create or replace function public.current_account_access()
returns jsonb language sql stable security invoker set search_path = ''
as $$
    with owned as (
        select s.id, s.created_at, s.status, app_private.shelter_can_operate(s.id) as complete
        from public.shelters s
        where s.representative_id = (select auth.uid())
    )
    select jsonb_build_object(
        'can_manage_shelters', exists (select 1 from owned where complete),
        'incomplete_shelter_id', (
            select id from owned
            where not complete and not exists (select 1 from owned where complete)
            order by (status = 'rejected') asc, created_at desc, id desc limit 1
        ),
        'is_admin', app_private.is_admin()
    );
$$;

create or replace function public.save_shelter_registration(
    p_name text,
    p_phone text,
    p_address text,
    p_city text,
    p_contact_email text default null,
    p_department public.bolivia_department default null,
    p_postal_code text default null,
    p_shelter_id uuid default null
)
returns public.shelters
language plpgsql security invoker set search_path = ''
as $$
declare
    actor uuid := auth.uid();
    shelter public.shelters;
begin
    if actor is null then
        raise exception 'Sign in to register a shelter' using errcode = '42501';
    end if;
    if nullif(btrim(p_name), '') is null or nullif(btrim(p_address), '') is null
        or nullif(btrim(p_city), '') is null or p_phone is null then
        raise exception 'Shelter details are required' using errcode = '22023';
    end if;

    if p_shelter_id is null then
        perform pg_catalog.pg_advisory_xact_lock(
            pg_catalog.hashtextextended('shelter-registration:' || actor::text, 0)
        );
        select * into shelter from public.shelters
        where representative_id = actor
        order by (status = 'pending') desc, created_at desc, id desc
        limit 1 for update;
    else
        select * into shelter from public.shelters
        where id = p_shelter_id and representative_id = actor for update;
        if not found then
            raise exception 'Shelter unavailable' using errcode = '42501';
        end if;
    end if;

    if p_shelter_id is null and shelter.status = 'rejected' then
        return shelter;
    end if;
    if shelter.id is null then
        insert into public.shelters (representative_id, name, phone, address, city, contact_email, department, postal_code)
        values (actor, btrim(p_name), p_phone, btrim(p_address), btrim(p_city),
            nullif(btrim(p_contact_email), ''), p_department, nullif(btrim(p_postal_code), ''))
        returning * into shelter;
    else
        update public.shelters set name = btrim(p_name), phone = p_phone, address = btrim(p_address),
            city = btrim(p_city), contact_email = nullif(btrim(p_contact_email), ''),
            department = p_department, postal_code = nullif(btrim(p_postal_code), '')
        where id = shelter.id and representative_id = actor
        returning * into shelter;
    end if;
    return shelter;
end;
$$;

-- Admins review submitted identity attempts. Prior registration decisions remain stored.
create function public.shelter_identity_review_status(public.shelters)
returns public.identity_status language sql stable security invoker set search_path = ''
as $$
    select v.status from public.identity_verifications v
    where v.shelter_id = $1.id and v.status in ('pending', 'approved', 'rejected')
    order by (v.status = 'pending') desc, v.submitted_at desc nulls last, v.id desc
    limit 1;
$$;

revoke execute on function public.shelter_identity_review_status(public.shelters),
    public.managed_shelter_registration_readiness() from public, anon, authenticated;
grant execute on function public.shelter_identity_review_status(public.shelters),
    public.managed_shelter_registration_readiness() to authenticated;

revoke execute on function public.review_shelter(uuid, boolean, text),
    app_private.review_shelter(uuid, boolean, text),
    public.reject_shelter(uuid, text, boolean),
    app_private.reject_shelter_with_reason(uuid, text, boolean)
    from public, anon, authenticated, service_role;

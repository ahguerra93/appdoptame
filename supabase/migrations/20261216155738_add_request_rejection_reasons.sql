alter table public.adoption_requests add column rejection_reason text;
alter table public.adoption_requests add column rejection_category text
    check (rejection_category in ('identity', 'other'));
alter table public.shelters add column rejection_category text
    check (rejection_category in ('identity', 'other'));

create function app_private.reject_adoption_with_reason(p_request_id uuid, p_reason text, p_identity_related boolean)
returns public.adoption_requests
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := auth.uid();
    request public.adoption_requests;
    pet public.pets;
begin
    if nullif(btrim(p_reason), '') is null or p_identity_related is null then
        raise exception 'A rejection reason and category are required' using errcode = '22023';
    end if;
    select p.* into pet from public.pets p join public.adoption_requests r on r.pet_id = p.id
    where r.id = p_request_id for no key update of p;
    if not found or not app_private.manages_shelter(pet.shelter_id) then
        raise exception 'Request unavailable' using errcode = '42501';
    end if;
    select * into request from public.adoption_requests where id = p_request_id for update;
    if request.status = 'rejected' then return request; end if;
    if request.status <> 'pending' then
        raise exception 'Only pending requests can be rejected' using errcode = '22023';
    end if;
    update public.adoption_requests set status = 'rejected', closed_at = clock_timestamp(),
        rejection_reason = btrim(p_reason),
        rejection_category = case when p_identity_related then 'identity' else 'other' end
    where id = request.id returning * into request;
    if p_identity_related and request.verification_id is not null then
        update public.identity_verifications
        set status = 'rejected', reviewed_by = actor, reviewed_at = clock_timestamp(),
            rejection_reason = btrim(p_reason)
        where id = request.verification_id and adoption_request_id = request.id and status = 'approved';
    end if;
    insert into public.adoption_status_history (request_id, from_status, to_status, changed_by)
    values (request.id, 'pending', 'rejected', actor);
    insert into public.notifications (profile_id, event_type, data)
    values (request.applicant_id, 'adoption_status_changed',
        jsonb_build_object('request_id', request.id, 'pet_id', pet.id, 'status', 'rejected'));
    return request;
end;
$$;

create function public.reject_adoption(p_request_id uuid, p_reason text, p_identity_related boolean)
returns public.adoption_requests language sql security invoker set search_path = ''
as $$ select app_private.reject_adoption_with_reason(p_request_id, p_reason, p_identity_related); $$;

revoke execute on function app_private.reject_adoption_with_reason(uuid,text,boolean),
    public.reject_adoption(uuid,text,boolean) from public, anon, authenticated;
grant execute on function app_private.reject_adoption_with_reason(uuid,text,boolean),
    public.reject_adoption(uuid,text,boolean) to authenticated;
revoke execute on function public.reject_adoption(uuid) from public, anon, authenticated;

create function app_private.reject_shelter_with_reason(p_shelter_id uuid, p_reason text, p_identity_related boolean)
returns public.shelters
language plpgsql security definer set search_path = ''
as $$
declare
    actor uuid := app_private.require_admin();
    shelter public.shelters;
begin
    if nullif(btrim(p_reason), '') is null or p_identity_related is null then
        raise exception 'A rejection reason and category are required' using errcode = '22023';
    end if;
    select * into shelter from public.shelters where id = p_shelter_id for update;
    if not found then raise exception 'Shelter unavailable' using errcode = '42501'; end if;
    if shelter.status = 'rejected' then return shelter; end if;
    if shelter.status <> 'pending' then
        raise exception 'Only pending shelters can be rejected' using errcode = '22023';
    end if;
    update public.shelters set status = 'rejected', reviewed_by = actor, reviewed_at = clock_timestamp(),
        rejection_reason = btrim(p_reason),
        rejection_category = case when p_identity_related then 'identity' else 'other' end
    where id = shelter.id returning * into shelter;
    if p_identity_related then
        update public.identity_verifications
        set status = 'rejected', reviewed_by = actor, reviewed_at = clock_timestamp(), rejection_reason = btrim(p_reason)
        where shelter_id = shelter.id and status = 'approved';
    end if;
    insert into public.notifications (profile_id, event_type, data)
    values (shelter.representative_id, 'shelter_reviewed',
        jsonb_build_object('shelter_id', shelter.id, 'status', 'rejected'));
    return shelter;
end;
$$;

create function public.reject_shelter(p_shelter_id uuid, p_reason text, p_identity_related boolean)
returns public.shelters language sql security invoker set search_path = ''
as $$ select app_private.reject_shelter_with_reason(p_shelter_id, p_reason, p_identity_related); $$;

revoke execute on function app_private.reject_shelter_with_reason(uuid,text,boolean),
    public.reject_shelter(uuid,text,boolean) from public, anon, authenticated;
grant execute on function app_private.reject_shelter_with_reason(uuid,text,boolean),
    public.reject_shelter(uuid,text,boolean) to authenticated;

create or replace function public.reject_adoption(p_request_id uuid)
returns public.adoption_requests language plpgsql security invoker set search_path = ''
as $$ begin raise exception 'A rejection reason and category are required' using errcode = '22023'; end; $$;

create or replace function public.review_shelter(p_shelter_id uuid, p_approved boolean, p_rejection_reason text default null)
returns public.shelters language plpgsql security invoker set search_path = ''
as $$
begin
    if p_approved is distinct from true then
        raise exception 'Use reject_shelter with a reason and category' using errcode = '22023';
    end if;
    return app_private.review_shelter(p_shelter_id, true, null);
end;
$$;

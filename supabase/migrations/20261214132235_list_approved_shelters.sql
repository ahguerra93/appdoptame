create function app_private.list_approved_shelters()
returns table (id uuid, name text, city text)
language sql stable security definer
set search_path = ''
as $$
    select s.id, s.name, s.city
    from public.shelters s
    where s.status = 'approved' and (select auth.uid()) is not null;
$$;

create function public.list_approved_shelters()
returns table (id uuid, name text, city text)
language sql stable security invoker
set search_path = ''
as $$
    select * from app_private.list_approved_shelters();
$$;

revoke execute on function app_private.list_approved_shelters(),
    public.list_approved_shelters() from public, anon, authenticated, service_role;
grant execute on function app_private.list_approved_shelters(),
    public.list_approved_shelters() to authenticated;

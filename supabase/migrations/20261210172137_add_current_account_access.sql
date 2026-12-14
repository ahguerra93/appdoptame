create function public.current_account_access()
returns jsonb
language sql stable security invoker
set search_path = ''
as $$
    select jsonb_build_object(
        'can_manage_shelters', exists (
            select 1 from public.shelters
            where representative_id = (select auth.uid())
              and status = 'approved'
        ),
        'is_admin', app_private.is_admin()
    );
$$;

revoke execute on function public.current_account_access()
    from public, anon, authenticated, service_role;
grant execute on function public.current_account_access() to authenticated;

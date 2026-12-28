-- A complete pending registration can open its dashboard before admin confirmation.
create or replace function public.current_account_access()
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
        'pending_shelter_id', (
            select s.id from public.shelters s
            where s.representative_id = (select auth.uid())
              and s.status = 'pending'
              and app_private.shelter_registration_ready(s.id)
            order by s.created_at desc, s.id desc
            limit 1
        ),
        'is_admin', app_private.is_admin()
    );
$$;

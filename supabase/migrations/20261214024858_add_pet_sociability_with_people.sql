alter table public.pets add column good_with_people boolean;

grant insert (good_with_people), update (good_with_people) on public.pets to authenticated;

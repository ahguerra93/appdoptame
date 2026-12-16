create type public.bolivia_department as enum (
    'beni', 'chuquisaca', 'cochabamba', 'la_paz', 'oruro',
    'pando', 'potosi', 'santa_cruz', 'tarija'
);

alter table public.profiles add column department public.bolivia_department;
alter table public.shelters add column department public.bolivia_department;

grant insert (department), update (department) on public.profiles to authenticated;
grant insert (department), update (department) on public.shelters to authenticated;

create type public.shelter_status as enum ('pending', 'approved', 'rejected');
create type public.pet_species as enum ('DOG');
create type public.pet_listing_status as enum ('draft', 'listed', 'archived', 'adopted');
create type public.pet_age_group as enum ('puppy', 'young', 'adult', 'senior');
create type public.pet_sex as enum ('male', 'female');
create type public.pet_size as enum ('small', 'medium', 'large');
create type public.pet_housing as enum ('house', 'apartment', 'both');
create type public.pet_energy as enum ('low', 'medium', 'high');
create type public.pet_temperament as enum (
    'playful', 'calm', 'affectionate', 'social', 'shy', 'protective',
    'curious', 'independent', 'loving'
);

create table public.profiles (
    id uuid primary key references auth.users (id) on delete cascade,
    first_name text,
    first_surname text,
    second_surname text,
    phone text,
    birth_date date,
    address text,
    city text,
    postal_code text,
    avatar_provider text,
    avatar_bucket text,
    avatar_object_key text,
    created_at timestamptz not null default now(),
    constraint profiles_phone_international check (phone ~ '^\+[1-9][0-9]{1,14}$'),
    constraint profiles_avatar_complete check (
        num_nonnulls(avatar_provider, avatar_bucket, avatar_object_key) in (0, 3)
    )
);

create table public.shelters (
    id uuid primary key default gen_random_uuid(),
    representative_id uuid not null references public.profiles (id),
    name text not null,
    contact_email text not null,
    phone text not null,
    address text not null,
    city text not null,
    postal_code text,
    status public.shelter_status not null default 'pending',
    reviewed_by uuid references public.profiles (id),
    reviewed_at timestamptz,
    rejection_reason text,
    created_at timestamptz not null default now(),
    constraint shelters_phone_international check (phone ~ '^\+[1-9][0-9]{1,14}$'),
    constraint shelters_review_details check (
        case status
            when 'pending' then num_nonnulls(reviewed_by, reviewed_at, rejection_reason) = 0
            when 'approved' then reviewed_by is not null and reviewed_at is not null
                and rejection_reason is null
            when 'rejected' then reviewed_by is not null and reviewed_at is not null
                and nullif(btrim(rejection_reason), '') is not null
        end
    )
);

create table public.pets (
    id uuid primary key default gen_random_uuid(),
    shelter_id uuid not null references public.shelters (id),
    species public.pet_species not null default 'DOG',
    name text not null,
    description text,
    age_group public.pet_age_group not null,
    sex public.pet_sex not null,
    size public.pet_size not null,
    listing_status public.pet_listing_status not null default 'draft',
    housing public.pet_housing,
    temperament public.pet_temperament[] not null default '{}',
    energy public.pet_energy,
    good_with_children boolean,
    good_with_other_pets boolean,
    sterilized boolean,
    vaccinations_up_to_date boolean,
    dewormed boolean,
    created_at timestamptz not null default now(),
    published_at timestamptz
);

create table public.pet_photos (
    id uuid primary key default gen_random_uuid(),
    pet_id uuid not null references public.pets (id) on delete cascade,
    provider text not null,
    bucket text not null,
    object_key text not null,
    sort_order integer not null default 0 check (sort_order >= 0),
    unique (pet_id, sort_order) deferrable initially immediate
);

create table public.favorites (
    profile_id uuid not null references public.profiles (id) on delete cascade,
    pet_id uuid not null references public.pets (id) on delete cascade,
    created_at timestamptz not null default now(),
    primary key (profile_id, pet_id)
);

create index shelters_representative_idx on public.shelters (representative_id);
create index pets_shelter_idx on public.pets (shelter_id);
create index pets_catalog_idx on public.pets (published_at desc nulls last, id)
    where listing_status = 'listed';
create index favorites_pet_idx on public.favorites (pet_id);

alter table public.profiles enable row level security;
alter table public.shelters enable row level security;
alter table public.pets enable row level security;
alter table public.pet_photos enable row level security;
alter table public.favorites enable row level security;

-- Client grants and per-role policies belong to the API and storage migrations.
revoke all on public.profiles, public.shelters, public.pets, public.pet_photos, public.favorites
    from public, anon, authenticated;
grant select, insert, update, delete
    on public.profiles, public.shelters, public.pets, public.pet_photos, public.favorites
    to service_role;

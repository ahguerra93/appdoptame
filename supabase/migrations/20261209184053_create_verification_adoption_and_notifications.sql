create type public.identity_status as enum ('draft', 'pending', 'approved', 'rejected');
create type public.identity_document_type as enum ('photo_with_id', 'official_id');
create type public.adoption_status as enum (
    'awaiting_verification', 'pending', 'in_progress', 'completed', 'rejected',
    'cancelled', 'closed_unavailable'
);
create type public.push_platform as enum ('android', 'ios');

create table public.identity_verifications (
    id uuid primary key default gen_random_uuid(),
    profile_id uuid not null references public.profiles (id),
    status public.identity_status not null default 'draft',
    created_at timestamptz not null default now(),
    submitted_at timestamptz,
    reviewed_by uuid references public.profiles (id),
    reviewed_at timestamptz,
    rejection_reason text,
    unique (id, profile_id),
    constraint identity_verifications_review_details check (
        case status
            when 'draft' then num_nonnulls(submitted_at, reviewed_by, reviewed_at, rejection_reason) = 0
            when 'pending' then submitted_at is not null
                and num_nonnulls(reviewed_by, reviewed_at, rejection_reason) = 0
            when 'approved' then submitted_at is not null and reviewed_by is not null
                and reviewed_at is not null and rejection_reason is null
            when 'rejected' then submitted_at is not null and reviewed_by is not null
                and reviewed_at is not null and nullif(btrim(rejection_reason), '') is not null
        end
    )
);

create table public.identity_documents (
    verification_id uuid not null references public.identity_verifications (id) on delete cascade,
    document_type public.identity_document_type not null,
    provider text not null,
    bucket text not null,
    object_key text not null,
    created_at timestamptz not null default now(),
    primary key (verification_id, document_type),
    unique (provider, bucket, object_key)
);

create table public.adoption_requests (
    id uuid primary key default gen_random_uuid(),
    pet_id uuid not null references public.pets (id),
    applicant_id uuid not null references public.profiles (id),
    verification_id uuid,
    status public.adoption_status not null default 'awaiting_verification',
    created_at timestamptz not null default now(),
    approved_at timestamptz,
    review_due_at timestamptz,
    closed_at timestamptz,
    home_visit_consented_at timestamptz,
    constraint adoption_requests_applicant_verification_fk
        foreign key (verification_id, applicant_id)
        references public.identity_verifications (id, profile_id),
    constraint adoption_requests_verification_required check (
        status not in ('pending', 'in_progress', 'completed', 'rejected')
        or verification_id is not null
    ),
    constraint adoption_requests_approval_dates check (
        (
            num_nonnulls(approved_at, review_due_at) = 0
            and status not in ('in_progress', 'completed')
        )
        or (
            approved_at is not null and review_due_at is not null
            and verification_id is not null
            and review_due_at > approved_at
            and status in ('in_progress', 'completed', 'cancelled')
        )
    ),
    constraint adoption_requests_closure_date check (
        (closed_at is not null) = (status in ('completed', 'rejected', 'cancelled', 'closed_unavailable'))
    )
);

create table public.adoption_status_history (
    id uuid primary key default gen_random_uuid(),
    request_id uuid not null references public.adoption_requests (id),
    from_status public.adoption_status,
    to_status public.adoption_status not null,
    changed_by uuid references public.profiles (id),
    changed_at timestamptz not null default now(),
    check (from_status is distinct from to_status)
);

create table public.notifications (
    id uuid primary key default gen_random_uuid(),
    profile_id uuid not null references public.profiles (id) on delete cascade,
    event_type text not null,
    data jsonb not null default '{}'::jsonb check (jsonb_typeof(data) = 'object'),
    created_at timestamptz not null default now(),
    read_at timestamptz
);

create table public.push_devices (
    id uuid primary key default gen_random_uuid(),
    profile_id uuid not null references public.profiles (id) on delete cascade,
    platform public.push_platform not null,
    push_token text not null unique,
    updated_at timestamptz not null default now()
);

create index identity_verifications_profile_idx
    on public.identity_verifications (profile_id, created_at desc);
create unique index identity_verifications_one_open_attempt_idx
    on public.identity_verifications (profile_id) where status in ('draft', 'pending');
create unique index identity_verifications_one_approval_idx
    on public.identity_verifications (profile_id) where status = 'approved';
create index adoption_requests_pet_idx on public.adoption_requests (pet_id, status, created_at desc);
create index adoption_requests_applicant_idx on public.adoption_requests (applicant_id, created_at desc);
create index adoption_requests_verification_idx on public.adoption_requests (verification_id);
create unique index adoption_requests_one_open_per_applicant_idx
    on public.adoption_requests (pet_id, applicant_id)
    where status in ('awaiting_verification', 'pending', 'in_progress');
-- A completed adoption keeps this slot occupied. A cancellation releases it.
create unique index adoption_requests_one_accepted_per_pet_idx
    on public.adoption_requests (pet_id)
    where status in ('in_progress', 'completed');
create index adoption_status_history_request_idx
    on public.adoption_status_history (request_id, changed_at);
create index notifications_profile_idx on public.notifications (profile_id, created_at desc);
create index push_devices_profile_idx on public.push_devices (profile_id);

alter table public.identity_verifications enable row level security;
alter table public.identity_documents enable row level security;
alter table public.adoption_requests enable row level security;
alter table public.adoption_status_history enable row level security;
alter table public.notifications enable row level security;
alter table public.push_devices enable row level security;

revoke all on public.identity_verifications, public.identity_documents, public.adoption_requests,
    public.adoption_status_history, public.notifications, public.push_devices
    from public, anon, authenticated;
grant select, insert, update, delete
    on public.identity_verifications, public.identity_documents, public.adoption_requests,
    public.adoption_status_history, public.notifications, public.push_devices
    to service_role;

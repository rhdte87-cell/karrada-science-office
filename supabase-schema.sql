-- Supabase starter schema for Karrada Science Office
create extension if not exists pgcrypto;
create table if not exists labs (
 id uuid primary key default gen_random_uuid(), name text not null, area text, street text,
 contact_name text, phone text, address text, latitude double precision, longitude double precision,
 status text not null default 'none' check(status in ('good','mid','bad','none')),
 status_reason text, notes text, created_at timestamptz default now(), updated_at timestamptz default now()
);
create table if not exists devices (
 id uuid primary key default gen_random_uuid(), name text not null, manufacturer text,
 technology text, specifications jsonb default '{}'::jsonb, tests text[], sample_types text[],
 consumables text, notes text, created_at timestamptz default now()
);
create table if not exists lab_devices (
 id uuid primary key default gen_random_uuid(), lab_id uuid references labs(id) on delete cascade,
 device_id uuid references devices(id) on delete cascade, relationship text not null default 'installed'
 check(relationship in ('installed','target','competitor')), notes text
);
create table if not exists competitors (
 id uuid primary key default gen_random_uuid(), name text not null, manufacturer text, model text,
 verified_facts text, comparison_notes text, created_at timestamptz default now()
);
create table if not exists visits (
 id uuid primary key default gen_random_uuid(), lab_id uuid references labs(id) on delete set null,
 visited_at timestamptz default now(), outcome text, requests text, objections text, notes text,
 follow_up_at date, created_at timestamptz default now()
);
create table if not exists technical_notes (
 id uuid primary key default gen_random_uuid(), title text not null, category text,
 symptoms text, cause text, solution text, references_text text, created_at timestamptz default now()
);
create table if not exists media (
 id uuid primary key default gen_random_uuid(), lab_id uuid references labs(id) on delete cascade,
 visit_id uuid references visits(id) on delete cascade, device_id uuid references devices(id) on delete cascade,
 storage_path text not null, caption text, created_at timestamptz default now()
);
-- Before production: enable RLS on every table and create owner-only policies.
-- Create a private Storage bucket named 'field-media'; restrict access to the authenticated owner.

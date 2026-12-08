create extension if not exists pgcrypto;

create table if not exists inbound_leads (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null,
  name text not null,
  email text not null,
  phone text not null default '',
  company_name text not null default '',
  hiring_model text not null default '',
  positions text not null default '',
  roles text not null default '',
  requirement_details text not null default '',
  source text not null default 'website_share_mandate',
  status text not null default 'new',
  owner_user_id uuid,
  internal_notes text not null default '',
  submitted_ip_hash text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_inbound_leads_company_updated
  on inbound_leads(company_id, updated_at desc);

create index if not exists idx_inbound_leads_company_status
  on inbound_leads(company_id, status, updated_at desc);

create index if not exists idx_inbound_leads_company_email
  on inbound_leads(company_id, email);

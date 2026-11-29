-- Candidate Intelligence Report: backward-compatible configuration and storage.
-- The feature stays disabled unless the company setting is explicitly enabled.

alter table public.company_clients
  add column if not exists branded_cv_format text not null default 'standard'
  check (branded_cv_format in ('standard', 'intelligence_report'));

alter table public.company_jobs
  add column if not exists branded_cv_format text not null default 'use_client_default'
  check (branded_cv_format in ('use_client_default', 'standard', 'intelligence_report'));

create table if not exists public.candidate_intelligence_report_settings (
  company_id uuid primary key references public.companies(id) on delete cascade,
  enabled boolean not null default false,
  monthly_generation_limit integer not null default 100 check (monthly_generation_limit between 1 and 5000),
  monthly_budget_inr numeric(12,2) not null default 0 check (monthly_budget_inr >= 0),
  updated_at timestamptz not null default now(),
  updated_by uuid references public.users(id) on delete set null
);

create table if not exists public.candidate_intelligence_reports (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  candidate_id uuid not null references public.candidates(id) on delete cascade,
  client_id uuid references public.company_clients(id) on delete set null,
  client_name text not null default '',
  job_id uuid not null references public.company_jobs(id) on delete cascade,
  assessment_id uuid references public.assessments(id) on delete set null,
  status text not null default 'draft' check (status in ('generating', 'draft', 'approved', 'failed', 'superseded')),
  source_fingerprint text not null default '',
  generated_content jsonb not null default '{}'::jsonb,
  edited_content jsonb not null default '{}'::jsonb,
  generated_at timestamptz,
  generated_by uuid references public.users(id) on delete set null,
  last_modified_at timestamptz not null default now(),
  last_modified_by uuid references public.users(id) on delete set null,
  ai_model text not null default '',
  input_tokens integer not null default 0,
  output_tokens integer not null default 0,
  estimated_cost_inr numeric(12,4) not null default 0,
  report_version integer not null default 1,
  error_message text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (company_id, candidate_id, job_id, client_name, report_version)
);

create unique index if not exists candidate_intelligence_reports_active_pair_idx
  on public.candidate_intelligence_reports(company_id, candidate_id, job_id, client_name)
  where status in ('generating', 'draft', 'approved');

create index if not exists candidate_intelligence_reports_company_month_idx
  on public.candidate_intelligence_reports(company_id, generated_at desc);

create index if not exists candidate_intelligence_reports_assessment_idx
  on public.candidate_intelligence_reports(assessment_id);

alter table public.candidate_intelligence_reports enable row level security;
alter table public.candidate_intelligence_report_settings enable row level security;

-- Browser clients do not access these tables directly. RecruitDesk uses its
-- existing server-side service-role backend plus application authorization.

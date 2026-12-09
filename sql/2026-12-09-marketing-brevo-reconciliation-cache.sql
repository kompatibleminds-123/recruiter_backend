create table if not exists marketing_campaign_brevo_reconciliations (
  campaign_id uuid primary key,
  company_id uuid not null,
  sent_count int not null default 0,
  failed_count int not null default 0,
  reconciled_at timestamptz not null default now()
);

create index if not exists idx_marketing_campaign_brevo_reconciliations_company
  on marketing_campaign_brevo_reconciliations(company_id, reconciled_at desc);

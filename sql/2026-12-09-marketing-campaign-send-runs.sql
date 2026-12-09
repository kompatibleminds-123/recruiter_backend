create table if not exists marketing_campaign_send_runs (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null,
  campaign_id uuid not null,
  provider text not null default 'brevo_marketing',
  brevo_campaign_id bigint,
  recipient_count int not null default 0,
  sent_at timestamptz,
  created_at timestamptz not null default now(),
  unique(campaign_id, brevo_campaign_id)
);

create index if not exists idx_marketing_campaign_send_runs_campaign
  on marketing_campaign_send_runs(company_id, campaign_id, sent_at desc);

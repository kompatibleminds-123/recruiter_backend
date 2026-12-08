create table if not exists marketing_candidate_campaign_recipients (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null,
  campaign_id uuid not null,
  candidate_id uuid not null,
  candidate_name text not null default '',
  email text not null default '',
  state text not null default 'ready',
  skip_reason text not null default '',
  brevo_message_id text,
  last_sent_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(campaign_id, candidate_id)
);

create index if not exists idx_marketing_candidate_campaign_recipients_campaign
  on marketing_candidate_campaign_recipients(company_id, campaign_id, state, updated_at asc);

BEGIN;

CREATE TABLE IF NOT EXISTS leads (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lead_no VARCHAR(40) NOT NULL UNIQUE,
  lead_type VARCHAR(20) NOT NULL CHECK (lead_type IN ('COMPANY', 'INDIVIDUAL', 'ORGANIZATION')),
  company_name VARCHAR(255),
  contact_name VARCHAR(160),
  email VARCHAR(255),
  phone VARCHAR(60),
  country_code CHAR(2) REFERENCES countries(code),
  source_code VARCHAR(40) REFERENCES lead_sources(code),
  status_code VARCHAR(40) NOT NULL REFERENCES lead_statuses(code),
  owner_user_id UUID REFERENCES app_users(id),
  converted_party_id UUID REFERENCES business_parties(id),
  notes TEXT,
  next_action VARCHAR(255),
  next_action_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS activities (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  activity_no VARCHAR(40) NOT NULL UNIQUE,
  activity_type_code VARCHAR(40) NOT NULL REFERENCES activity_types(code),
  subject VARCHAR(255) NOT NULL,
  description TEXT,
  lead_id UUID REFERENCES leads(id) ON DELETE CASCADE,
  party_id UUID REFERENCES business_parties(id) ON DELETE CASCADE,
  opportunity_id UUID,
  owner_user_id UUID REFERENCES app_users(id),
  activity_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  next_action VARCHAR(255) NOT NULL,
  next_action_at TIMESTAMPTZ,
  status VARCHAR(20) NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN', 'DONE', 'CANCELLED')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (lead_id IS NOT NULL OR party_id IS NOT NULL)
);

CREATE TABLE IF NOT EXISTS opportunity_stages (
  code VARCHAR(40) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  sequence_no INTEGER NOT NULL,
  probability_percent NUMERIC(5, 2) NOT NULL DEFAULT 0 CHECK (probability_percent >= 0 AND probability_percent <= 100),
  is_terminal BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS opportunities (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  opportunity_no VARCHAR(40) NOT NULL UNIQUE,
  name VARCHAR(255) NOT NULL,
  party_id UUID REFERENCES business_parties(id),
  lead_id UUID REFERENCES leads(id),
  stage_code VARCHAR(40) NOT NULL REFERENCES opportunity_stages(code),
  owner_user_id UUID REFERENCES app_users(id),
  expected_value NUMERIC(18, 4),
  currency_code CHAR(3) NOT NULL DEFAULT 'USD' REFERENCES currencies(code),
  expected_close_date DATE,
  next_action VARCHAR(255) NOT NULL,
  next_action_at TIMESTAMPTZ,
  requirements TEXT,
  lost_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE activities
  DROP CONSTRAINT IF EXISTS activities_opportunity_id_fkey;
ALTER TABLE activities
  ADD CONSTRAINT activities_opportunity_id_fkey
  FOREIGN KEY (opportunity_id) REFERENCES opportunities(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_leads_status ON leads(status_code);
CREATE INDEX IF NOT EXISTS idx_leads_owner ON leads(owner_user_id);
CREATE INDEX IF NOT EXISTS idx_leads_next_action ON leads(next_action_at);
CREATE INDEX IF NOT EXISTS idx_activities_owner_status ON activities(owner_user_id, status);
CREATE INDEX IF NOT EXISTS idx_activities_next_action ON activities(next_action_at);
CREATE INDEX IF NOT EXISTS idx_opportunities_stage ON opportunities(stage_code);
CREATE INDEX IF NOT EXISTS idx_opportunities_owner ON opportunities(owner_user_id);

INSERT INTO opportunity_stages (code, name, sequence_no, probability_percent, is_terminal) VALUES
  ('PROFILING', 'Lead Profiling', 10, 10, FALSE),
  ('PROPOSAL', 'Proposal / Quotation', 20, 30, FALSE),
  ('FOLLOW_UP', 'Follow-up', 30, 50, FALSE),
  ('NEGOTIATION', 'Negotiation', 40, 70, FALSE),
  ('WON', 'Won', 90, 100, TRUE),
  ('LOST', 'Lost', 100, 0, TRUE)
ON CONFLICT (code) DO NOTHING;

COMMIT;

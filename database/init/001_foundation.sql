CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS app_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) NOT NULL UNIQUE,
  display_name VARCHAR(160) NOT NULL,
  site_office VARCHAR(30) NOT NULL CHECK (site_office IN ('JAKARTA', 'CALIFORNIA')),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS mybos_roles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code VARCHAR(40) NOT NULL UNIQUE,
  name VARCHAR(80) NOT NULL
);

CREATE TABLE IF NOT EXISTS mybos_user_roles (
  user_id UUID NOT NULL REFERENCES app_users(id) ON DELETE CASCADE,
  role_id UUID NOT NULL REFERENCES mybos_roles(id) ON DELETE CASCADE,
  PRIMARY KEY (user_id, role_id)
);

CREATE TABLE IF NOT EXISTS business_parties (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  party_no VARCHAR(40) NOT NULL UNIQUE,
  party_type VARCHAR(20) NOT NULL CHECK (party_type IN ('CUSTOMER', 'SUPPLIER', 'BOTH', 'LEAD')),
  legal_name VARCHAR(255) NOT NULL,
  country_code CHAR(2),
  preferred_language VARCHAR(5) NOT NULL DEFAULT 'en',
  default_currency CHAR(3) NOT NULL DEFAULT 'USD',
  status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS audit_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_user_id UUID REFERENCES app_users(id),
  entity_type VARCHAR(80) NOT NULL,
  entity_id UUID,
  action VARCHAR(40) NOT NULL,
  change_summary JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO mybos_roles (code, name) VALUES
  ('MAKER', 'Maker'),
  ('CHECKER', 'Checker'),
  ('APPROVAL', 'Approval')
ON CONFLICT (code) DO NOTHING;

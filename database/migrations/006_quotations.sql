BEGIN;

CREATE TABLE IF NOT EXISTS quotation_statuses (
  code VARCHAR(30) PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  sequence_no INTEGER NOT NULL,
  is_terminal BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS quotations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quotation_no VARCHAR(40) NOT NULL UNIQUE,
  version_no INTEGER NOT NULL DEFAULT 1 CHECK (version_no > 0),
  party_id UUID NOT NULL REFERENCES business_parties(id),
  opportunity_id UUID REFERENCES opportunities(id),
  owner_user_id UUID REFERENCES app_users(id),
  status_code VARCHAR(30) NOT NULL REFERENCES quotation_statuses(code),
  language_code VARCHAR(5) NOT NULL DEFAULT 'en',
  currency_code CHAR(3) NOT NULL REFERENCES currencies(code),
  issue_date DATE NOT NULL DEFAULT current_date,
  valid_until DATE NOT NULL,
  subtotal NUMERIC(18, 4) NOT NULL DEFAULT 0,
  discount_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  freight_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  additional_cost_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  cost_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  grand_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  gross_margin NUMERIC(18, 4) NOT NULL DEFAULT 0,
  gross_margin_percent NUMERIC(8, 4) NOT NULL DEFAULT 0,
  payment_term_code VARCHAR(30) REFERENCES payment_terms(code),
  incoterm_code VARCHAR(10) REFERENCES incoterms(code),
  delivery_estimate VARCHAR(160),
  exclusions TEXT,
  terms_and_conditions TEXT,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS quotation_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quotation_id UUID NOT NULL REFERENCES quotations(id) ON DELETE CASCADE,
  line_no INTEGER NOT NULL,
  product_id UUID REFERENCES products(id),
  service_id UUID REFERENCES services(id),
  description VARCHAR(500) NOT NULL,
  quantity NUMERIC(18, 4) NOT NULL DEFAULT 1 CHECK (quantity > 0),
  unit VARCHAR(30),
  unit_cost NUMERIC(18, 4) NOT NULL DEFAULT 0,
  unit_price NUMERIC(18, 4) NOT NULL DEFAULT 0,
  discount_percent NUMERIC(8, 4) NOT NULL DEFAULT 0 CHECK (discount_percent >= 0 AND discount_percent <= 100),
  line_subtotal NUMERIC(18, 4) NOT NULL DEFAULT 0,
  line_discount NUMERIC(18, 4) NOT NULL DEFAULT 0,
  line_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  line_cost NUMERIC(18, 4) NOT NULL DEFAULT 0,
  UNIQUE (quotation_id, line_no),
  CHECK (product_id IS NOT NULL OR service_id IS NOT NULL OR description IS NOT NULL)
);

CREATE TABLE IF NOT EXISTS quotation_approvals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quotation_id UUID NOT NULL REFERENCES quotations(id) ON DELETE CASCADE,
  approver_user_id UUID REFERENCES app_users(id),
  approval_level INTEGER NOT NULL DEFAULT 1,
  decision VARCHAR(20) NOT NULL DEFAULT 'PENDING' CHECK (decision IN ('PENDING', 'APPROVED', 'REJECTED', 'REVISION_REQUIRED')),
  comments TEXT,
  decided_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS quotation_versions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quotation_id UUID NOT NULL REFERENCES quotations(id) ON DELETE CASCADE,
  version_no INTEGER NOT NULL,
  snapshot JSONB NOT NULL,
  change_summary TEXT,
  created_by UUID REFERENCES app_users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (quotation_id, version_no)
);

INSERT INTO quotation_statuses (code, name, sequence_no, is_terminal) VALUES
  ('DRAFT', 'Draft', 10, FALSE),
  ('SUBMITTED', 'Submitted for Approval', 20, FALSE),
  ('NEGOTIATION', 'Negotiation', 30, FALSE),
  ('APPROVED', 'Approved', 40, FALSE),
  ('SENT', 'Sent to Customer', 50, FALSE),
  ('WON', 'Won', 90, TRUE),
  ('LOST', 'Lost', 91, TRUE),
  ('EXPIRED', 'Expired', 92, TRUE),
  ('REJECTED', 'Rejected', 93, TRUE)
ON CONFLICT (code) DO NOTHING;

CREATE INDEX IF NOT EXISTS idx_quotations_party ON quotations(party_id);
CREATE INDEX IF NOT EXISTS idx_quotations_opportunity ON quotations(opportunity_id);
CREATE INDEX IF NOT EXISTS idx_quotations_status ON quotations(status_code);
CREATE INDEX IF NOT EXISTS idx_quotations_valid_until ON quotations(valid_until);
CREATE INDEX IF NOT EXISTS idx_quotation_items_quotation ON quotation_items(quotation_id);
CREATE INDEX IF NOT EXISTS idx_quotation_approvals_pending ON quotation_approvals(decision);

COMMIT;

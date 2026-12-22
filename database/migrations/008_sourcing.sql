BEGIN;

CREATE TABLE IF NOT EXISTS supplier_ratings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  supplier_id UUID NOT NULL REFERENCES business_parties(id) ON DELETE CASCADE,
  rating_period DATE NOT NULL DEFAULT current_date,
  quality_score NUMERIC(5, 2) CHECK (quality_score >= 0 AND quality_score <= 100),
  price_score NUMERIC(5, 2) CHECK (price_score >= 0 AND price_score <= 100),
  delivery_score NUMERIC(5, 2) CHECK (delivery_score >= 0 AND delivery_score <= 100),
  communication_score NUMERIC(5, 2) CHECK (communication_score >= 0 AND communication_score <= 100),
  overall_score NUMERIC(5, 2) CHECK (overall_score >= 0 AND overall_score <= 100),
  comments TEXT,
  rated_by UUID REFERENCES app_users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS sourcing_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_no VARCHAR(40) NOT NULL UNIQUE,
  party_id UUID REFERENCES business_parties(id),
  opportunity_id UUID REFERENCES opportunities(id),
  requested_by UUID REFERENCES app_users(id),
  status VARCHAR(30) NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN', 'SEARCHING', 'COMPARISON', 'SELECTED', 'CANCELLED', 'CLOSED')),
  required_date DATE,
  target_currency CHAR(3) NOT NULL DEFAULT 'USD' REFERENCES currencies(code),
  target_price NUMERIC(18, 4),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS sourcing_request_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sourcing_request_id UUID NOT NULL REFERENCES sourcing_requests(id) ON DELETE CASCADE,
  line_no INTEGER NOT NULL,
  product_id UUID REFERENCES products(id),
  product_name VARCHAR(180) NOT NULL,
  specification TEXT,
  quantity NUMERIC(18, 4) NOT NULL CHECK (quantity > 0),
  unit VARCHAR(30) NOT NULL,
  packaging VARCHAR(120),
  origin_country_code CHAR(2) REFERENCES countries(code),
  UNIQUE (sourcing_request_id, line_no)
);

CREATE TABLE IF NOT EXISTS supplier_quotes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sourcing_request_id UUID NOT NULL REFERENCES sourcing_requests(id) ON DELETE CASCADE,
  supplier_id UUID NOT NULL REFERENCES business_parties(id),
  quote_reference VARCHAR(100),
  currency_code CHAR(3) NOT NULL REFERENCES currencies(code),
  unit_price NUMERIC(18, 4),
  total_price NUMERIC(18, 4),
  moq NUMERIC(18, 4),
  lead_time_days INTEGER CHECK (lead_time_days >= 0),
  payment_term_code VARCHAR(30) REFERENCES payment_terms(code),
  incoterm_code VARCHAR(10) REFERENCES incoterms(code),
  valid_until DATE,
  quality_notes TEXT,
  document_url TEXT,
  status VARCHAR(20) NOT NULL DEFAULT 'RECEIVED' CHECK (status IN ('REQUESTED', 'RECEIVED', 'SHORTLISTED', 'SELECTED', 'REJECTED')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS sourcing_comparisons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sourcing_request_id UUID NOT NULL REFERENCES sourcing_requests(id) ON DELETE CASCADE,
  supplier_quote_id UUID NOT NULL REFERENCES supplier_quotes(id) ON DELETE CASCADE,
  price_rank INTEGER,
  lead_time_rank INTEGER,
  quality_rank INTEGER,
  total_score NUMERIC(8, 2),
  recommendation TEXT,
  is_recommended BOOLEAN NOT NULL DEFAULT FALSE,
  UNIQUE (sourcing_request_id, supplier_quote_id)
);

CREATE INDEX IF NOT EXISTS idx_sourcing_requests_status ON sourcing_requests(status);
CREATE INDEX IF NOT EXISTS idx_sourcing_requests_party ON sourcing_requests(party_id);
CREATE INDEX IF NOT EXISTS idx_sourcing_items_request ON sourcing_request_items(sourcing_request_id);
CREATE INDEX IF NOT EXISTS idx_supplier_quotes_request ON supplier_quotes(sourcing_request_id);
CREATE INDEX IF NOT EXISTS idx_supplier_quotes_supplier ON supplier_quotes(supplier_id);
CREATE INDEX IF NOT EXISTS idx_supplier_ratings_supplier ON supplier_ratings(supplier_id);

COMMIT;

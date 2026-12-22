BEGIN;

CREATE TABLE IF NOT EXISTS currencies (
  code CHAR(3) PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  symbol VARCHAR(8),
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS countries (
  code CHAR(2) PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  region VARCHAR(80),
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS ports (
  code VARCHAR(10) PRIMARY KEY,
  name VARCHAR(160) NOT NULL,
  country_code CHAR(2) REFERENCES countries(code),
  port_type VARCHAR(20) NOT NULL CHECK (port_type IN ('SEA', 'AIR', 'LAND', 'MULTI')),
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS payment_terms (
  code VARCHAR(30) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  days_due INTEGER NOT NULL DEFAULT 0 CHECK (days_due >= 0),
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS incoterms (
  code VARCHAR(10) PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  mode VARCHAR(20),
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS product_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code VARCHAR(40) NOT NULL UNIQUE,
  name VARCHAR(120) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sku VARCHAR(60) NOT NULL UNIQUE,
  name VARCHAR(180) NOT NULL,
  category_id UUID REFERENCES product_categories(id),
  description TEXT,
  origin_country_code CHAR(2) REFERENCES countries(code),
  unit VARCHAR(30) NOT NULL DEFAULT 'unit',
  packaging VARCHAR(120),
  moq NUMERIC(18, 4),
  default_currency CHAR(3) NOT NULL DEFAULT 'USD' REFERENCES currencies(code),
  standard_cost NUMERIC(18, 4),
  standard_price NUMERIC(18, 4),
  status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS services (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code VARCHAR(40) NOT NULL UNIQUE,
  name VARCHAR(120) NOT NULL,
  service_type VARCHAR(30) NOT NULL CHECK (service_type IN ('AIR_FREIGHT', 'OCEAN_FREIGHT', 'DRAYAGE', 'OTHER')),
  default_currency CHAR(3) NOT NULL DEFAULT 'USD' REFERENCES currencies(code),
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS party_contacts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  party_id UUID NOT NULL REFERENCES business_parties(id) ON DELETE CASCADE,
  full_name VARCHAR(160) NOT NULL,
  job_title VARCHAR(120),
  email VARCHAR(255),
  phone VARCHAR(60),
  is_primary BOOLEAN NOT NULL DEFAULT FALSE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS lead_sources (
  code VARCHAR(40) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS lead_statuses (
  code VARCHAR(40) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  sequence_no INTEGER NOT NULL,
  is_terminal BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS activity_types (
  code VARCHAR(40) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS app_settings (
  setting_key VARCHAR(120) PRIMARY KEY,
  setting_value TEXT NOT NULL,
  description TEXT,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_party_contacts_party ON party_contacts(party_id);
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_origin ON products(origin_country_code);

COMMIT;

BEGIN;

CREATE TABLE IF NOT EXISTS invoice_statuses (
  code VARCHAR(30) PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  sequence_no INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS invoices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_no VARCHAR(40) NOT NULL UNIQUE,
  party_id UUID NOT NULL REFERENCES business_parties(id),
  quotation_id UUID REFERENCES quotations(id),
  shipment_id UUID REFERENCES shipments(id),
  invoice_type VARCHAR(30) NOT NULL DEFAULT 'CUSTOMER' CHECK (invoice_type IN ('CUSTOMER', 'PROFORMA', 'CREDIT_NOTE')),
  status_code VARCHAR(30) NOT NULL REFERENCES invoice_statuses(code),
  currency_code CHAR(3) NOT NULL REFERENCES currencies(code),
  issue_date DATE NOT NULL DEFAULT current_date,
  due_date DATE NOT NULL,
  subtotal NUMERIC(18, 4) NOT NULL DEFAULT 0,
  discount_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  additional_cost_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  grand_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  paid_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  outstanding_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  payment_reference VARCHAR(120),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS invoice_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_id UUID NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
  line_no INTEGER NOT NULL,
  description VARCHAR(500) NOT NULL,
  quantity NUMERIC(18, 4) NOT NULL DEFAULT 1 CHECK (quantity > 0),
  unit VARCHAR(30),
  unit_price NUMERIC(18, 4) NOT NULL DEFAULT 0,
  line_total NUMERIC(18, 4) NOT NULL DEFAULT 0,
  UNIQUE (invoice_id, line_no)
);

CREATE TABLE IF NOT EXISTS invoice_payment_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_id UUID NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
  payment_date DATE NOT NULL,
  amount NUMERIC(18, 4) NOT NULL CHECK (amount > 0),
  currency_code CHAR(3) NOT NULL REFERENCES currencies(code),
  reference_no VARCHAR(120),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO invoice_statuses (code, name, sequence_no) VALUES
  ('DRAFT', 'Draft', 10),
  ('ISSUED', 'Issued', 20),
  ('PARTIALLY_PAID', 'Partially Paid', 30),
  ('PAID', 'Paid', 40),
  ('OVERDUE', 'Overdue', 50),
  ('CANCELLED', 'Cancelled', 90)
ON CONFLICT (code) DO NOTHING;

CREATE INDEX IF NOT EXISTS idx_invoices_party ON invoices(party_id);
CREATE INDEX IF NOT EXISTS idx_invoices_status ON invoices(status_code);
CREATE INDEX IF NOT EXISTS idx_invoices_due_date ON invoices(due_date);
CREATE INDEX IF NOT EXISTS idx_invoices_shipment ON invoices(shipment_id);
CREATE INDEX IF NOT EXISTS idx_invoice_items_invoice ON invoice_items(invoice_id);
CREATE INDEX IF NOT EXISTS idx_invoice_payments_invoice ON invoice_payment_records(invoice_id);

COMMIT;

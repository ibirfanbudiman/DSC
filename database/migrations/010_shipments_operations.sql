BEGIN;

CREATE TABLE IF NOT EXISTS shipment_statuses (
  code VARCHAR(30) PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  sequence_no INTEGER NOT NULL,
  is_terminal BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS shipments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  shipment_no VARCHAR(40) NOT NULL UNIQUE,
  party_id UUID REFERENCES business_parties(id),
  quotation_id UUID REFERENCES quotations(id),
  opportunity_id UUID REFERENCES opportunities(id),
  mode VARCHAR(20) NOT NULL CHECK (mode IN ('AIR_FREIGHT', 'OCEAN_FREIGHT', 'DRAYAGE')),
  status_code VARCHAR(30) NOT NULL REFERENCES shipment_statuses(code),
  bl_awb_no VARCHAR(100),
  booking_no VARCHAR(100),
  carrier_name VARCHAR(160),
  vessel_flight_no VARCHAR(160),
  origin_port_code VARCHAR(10) REFERENCES ports(code),
  destination_port_code VARCHAR(10) REFERENCES ports(code),
  origin_location VARCHAR(255),
  destination_location VARCHAR(255),
  etd TIMESTAMPTZ,
  eta TIMESTAMPTZ,
  atd TIMESTAMPTZ,
  ata TIMESTAMPTZ,
  owner_user_id UUID REFERENCES app_users(id),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS shipment_units (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  shipment_id UUID NOT NULL REFERENCES shipments(id) ON DELETE CASCADE,
  unit_type VARCHAR(20) NOT NULL CHECK (unit_type IN ('CONTAINER', 'PACKAGE', 'PALLET', 'TRUCK')),
  unit_no VARCHAR(100),
  package_type VARCHAR(100),
  quantity NUMERIC(18, 4) NOT NULL DEFAULT 1 CHECK (quantity > 0),
  gross_weight_kg NUMERIC(18, 4),
  volume_cbm NUMERIC(18, 4),
  description TEXT
);

CREATE TABLE IF NOT EXISTS shipment_milestones (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  shipment_id UUID NOT NULL REFERENCES shipments(id) ON DELETE CASCADE,
  milestone_code VARCHAR(40) NOT NULL,
  milestone_name VARCHAR(120) NOT NULL,
  planned_at TIMESTAMPTZ,
  actual_at TIMESTAMPTZ,
  status VARCHAR(20) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'COMPLETED', 'DELAYED', 'SKIPPED')),
  notes TEXT,
  updated_by UUID REFERENCES app_users(id),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (shipment_id, milestone_code)
);

CREATE TABLE IF NOT EXISTS shipment_costs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  shipment_id UUID NOT NULL REFERENCES shipments(id) ON DELETE CASCADE,
  cost_type VARCHAR(40) NOT NULL,
  description VARCHAR(255),
  amount NUMERIC(18, 4) NOT NULL CHECK (amount >= 0),
  currency_code CHAR(3) NOT NULL REFERENCES currencies(code),
  is_billable BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS shipment_notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  shipment_id UUID NOT NULL REFERENCES shipments(id) ON DELETE CASCADE,
  notification_type VARCHAR(30) NOT NULL CHECK (notification_type IN ('ETD', 'ETA', 'DELAY', 'ARRIVAL', 'DELIVERY')),
  recipient_email VARCHAR(255),
  scheduled_at TIMESTAMPTZ,
  sent_at TIMESTAMPTZ,
  status VARCHAR(20) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'SENT', 'FAILED', 'CANCELLED')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO shipment_statuses (code, name, sequence_no, is_terminal) VALUES
  ('RFQ', 'RFQ', 10, FALSE),
  ('BOOKING_CONFIRMED', 'Booking Confirmed', 20, FALSE),
  ('CARGO_RECEIVED', 'Cargo Received', 30, FALSE),
  ('DOCUMENTS_COMPLETED', 'Documents Completed', 40, FALSE),
  ('DEPARTED', 'Departed', 50, FALSE),
  ('IN_TRANSIT', 'In Transit', 60, FALSE),
  ('ARRIVED', 'Arrived', 70, FALSE),
  ('DELIVERED', 'Delivered', 90, TRUE),
  ('CLOSED', 'Closed', 100, TRUE),
  ('DELAYED', 'Delayed', 80, FALSE)
ON CONFLICT (code) DO NOTHING;

CREATE INDEX IF NOT EXISTS idx_shipments_party ON shipments(party_id);
CREATE INDEX IF NOT EXISTS idx_shipments_status ON shipments(status_code);
CREATE INDEX IF NOT EXISTS idx_shipments_mode ON shipments(mode);
CREATE INDEX IF NOT EXISTS idx_shipments_bl_awb ON shipments(bl_awb_no);
CREATE INDEX IF NOT EXISTS idx_shipments_eta ON shipments(eta);
CREATE INDEX IF NOT EXISTS idx_shipment_units_shipment ON shipment_units(shipment_id);
CREATE INDEX IF NOT EXISTS idx_shipment_milestones_shipment ON shipment_milestones(shipment_id);
CREATE INDEX IF NOT EXISTS idx_shipment_costs_shipment ON shipment_costs(shipment_id);

COMMIT;

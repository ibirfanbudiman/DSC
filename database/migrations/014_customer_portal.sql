BEGIN;

CREATE TABLE IF NOT EXISTS portal_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  party_id UUID NOT NULL REFERENCES business_parties(id) ON DELETE CASCADE,
  email VARCHAR(255) NOT NULL,
  full_name VARCHAR(160) NOT NULL,
  access_role VARCHAR(30) NOT NULL DEFAULT 'CUSTOMER_ADMIN' CHECK (access_role IN ('CUSTOMER_ADMIN', 'CUSTOMER_VIEWER', 'CUSTOMER_FINANCE')),
  invitation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING' CHECK (invitation_status IN ('PENDING', 'ACCEPTED', 'REVOKED', 'EXPIRED')),
  invited_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  accepted_at TIMESTAMPTZ,
  last_login_at TIMESTAMPTZ,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  UNIQUE (party_id, email)
);

CREATE TABLE IF NOT EXISTS portal_documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  party_id UUID NOT NULL REFERENCES business_parties(id) ON DELETE CASCADE,
  quotation_id UUID REFERENCES quotations(id),
  shipment_id UUID REFERENCES shipments(id),
  invoice_id UUID REFERENCES invoices(id),
  document_type VARCHAR(40) NOT NULL CHECK (document_type IN ('QUOTATION', 'INVOICE', 'BL_AWB', 'PACKING_LIST', 'COMMERCIAL_INVOICE', 'OTHER')),
  document_name VARCHAR(255) NOT NULL,
  storage_key TEXT NOT NULL,
  visibility VARCHAR(20) NOT NULL DEFAULT 'CUSTOMER' CHECK (visibility IN ('CUSTOMER', 'INTERNAL')),
  uploaded_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  uploaded_by UUID REFERENCES app_users(id)
);

CREATE TABLE IF NOT EXISTS customer_tickets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_no VARCHAR(40) NOT NULL UNIQUE,
  party_id UUID NOT NULL REFERENCES business_parties(id) ON DELETE CASCADE,
  portal_user_id UUID REFERENCES portal_users(id),
  shipment_id UUID REFERENCES shipments(id),
  invoice_id UUID REFERENCES invoices(id),
  category VARCHAR(30) NOT NULL CHECK (category IN ('COMPLAINT', 'BILLING_INQUIRY', 'SHIPMENT_INQUIRY', 'DOCUMENT_REQUEST', 'GENERAL')),
  priority VARCHAR(20) NOT NULL DEFAULT 'NORMAL' CHECK (priority IN ('LOW', 'NORMAL', 'HIGH', 'URGENT')),
  subject VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN', 'IN_PROGRESS', 'WAITING_CUSTOMER', 'RESOLVED', 'CLOSED', 'CANCELLED')),
  assigned_to UUID REFERENCES app_users(id),
  opened_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  resolved_at TIMESTAMPTZ,
  closed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS customer_ticket_messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_id UUID NOT NULL REFERENCES customer_tickets(id) ON DELETE CASCADE,
  portal_user_id UUID REFERENCES portal_users(id),
  internal_user_id UUID REFERENCES app_users(id),
  message TEXT NOT NULL,
  is_internal BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK ((portal_user_id IS NOT NULL AND internal_user_id IS NULL) OR (portal_user_id IS NULL AND internal_user_id IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS portal_invitations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  party_id UUID NOT NULL REFERENCES business_parties(id) ON DELETE CASCADE,
  email VARCHAR(255) NOT NULL,
  invitation_token_hash VARCHAR(255) NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  accepted_at TIMESTAMPTZ,
  revoked_at TIMESTAMPTZ,
  created_by UUID REFERENCES app_users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_portal_users_party ON portal_users(party_id);
CREATE INDEX IF NOT EXISTS idx_portal_documents_party ON portal_documents(party_id);
CREATE INDEX IF NOT EXISTS idx_portal_documents_visibility ON portal_documents(visibility);
CREATE INDEX IF NOT EXISTS idx_tickets_party_status ON customer_tickets(party_id, status);
CREATE INDEX IF NOT EXISTS idx_tickets_assigned ON customer_tickets(assigned_to, status);
CREATE INDEX IF NOT EXISTS idx_ticket_messages_ticket ON customer_ticket_messages(ticket_id);

COMMIT;

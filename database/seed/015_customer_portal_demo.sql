BEGIN;

INSERT INTO portal_users (party_id, email, full_name, access_role, invitation_status)
SELECT bp.id, 'portal.admin@example.demo', 'Michael Carter', 'CUSTOMER_ADMIN', 'ACCEPTED'
FROM business_parties bp
WHERE bp.party_no = 'DEMO-CUS-0001'
  AND NOT EXISTS (SELECT 1 FROM portal_users WHERE email = 'portal.admin@example.demo');

INSERT INTO portal_documents (party_id, quotation_id, shipment_id, invoice_id, document_type, document_name, storage_key, visibility)
SELECT bp.id, q.id, s.id, i.id, 'QUOTATION', 'DEMO-QUO-0001.pdf', 'demo/customer/DEMO-QUO-0001.pdf', 'CUSTOMER'
FROM business_parties bp
JOIN quotations q ON q.quotation_no = 'DEMO-QUO-0001'
JOIN shipments s ON s.shipment_no = 'DEMO-SHP-0001'
JOIN invoices i ON i.invoice_no = 'DEMO-INV-0001'
WHERE bp.party_no = 'DEMO-CUS-0001'
  AND NOT EXISTS (SELECT 1 FROM portal_documents WHERE document_name = 'DEMO-QUO-0001.pdf');

INSERT INTO customer_tickets (ticket_no, party_id, portal_user_id, shipment_id, category, priority, subject, description, status)
SELECT 'DEMO-TKT-0001', bp.id, pu.id, s.id, 'SHIPMENT_INQUIRY', 'NORMAL',
       'Request for shipment status update', 'Please provide the latest shipment milestone and ETA update.', 'OPEN'
FROM business_parties bp
JOIN portal_users pu ON pu.email = 'portal.admin@example.demo'
JOIN shipments s ON s.shipment_no = 'DEMO-SHP-0001'
WHERE bp.party_no = 'DEMO-CUS-0001'
  AND NOT EXISTS (SELECT 1 FROM customer_tickets WHERE ticket_no = 'DEMO-TKT-0001');

INSERT INTO customer_ticket_messages (ticket_id, portal_user_id, message, is_internal)
SELECT t.id, pu.id, 'Customer requested the latest shipment progress.', FALSE
FROM customer_tickets t
JOIN portal_users pu ON pu.email = 'portal.admin@example.demo'
WHERE t.ticket_no = 'DEMO-TKT-0001'
  AND NOT EXISTS (SELECT 1 FROM customer_ticket_messages WHERE ticket_id = t.id);

COMMIT;

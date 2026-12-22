BEGIN;

INSERT INTO invoices (
  invoice_no, party_id, quotation_id, shipment_id, invoice_type, status_code,
  currency_code, issue_date, due_date, subtotal, grand_total, paid_total,
  outstanding_total, payment_reference, notes
)
SELECT
  'DEMO-INV-0001', bp.id, q.id, s.id, 'CUSTOMER', 'ISSUED', 'USD',
  current_date - 5, current_date + 25, 10500, 10500, 2500, 8000,
  'DEMO-PAYMENT-REF-001', 'Demonstration invoice for AR monitoring.'
FROM business_parties bp
JOIN quotations q ON q.quotation_no = 'DEMO-QUO-0001'
JOIN shipments s ON s.shipment_no = 'DEMO-SHP-0001'
WHERE bp.party_no = 'DEMO-CUS-0001'
  AND NOT EXISTS (SELECT 1 FROM invoices WHERE invoice_no = 'DEMO-INV-0001');

INSERT INTO invoice_items (invoice_id, line_no, description, quantity, unit, unit_price, line_total)
SELECT i.id, 1, 'Coffee and spices supply plus freight service', 1, 'lot', 10500, 10500
FROM invoices i
WHERE i.invoice_no = 'DEMO-INV-0001'
  AND NOT EXISTS (SELECT 1 FROM invoice_items WHERE invoice_id = i.id);

INSERT INTO invoice_payment_records (invoice_id, payment_date, amount, currency_code, reference_no, notes)
SELECT i.id, current_date - 2, 2500, 'USD', 'DEMO-PAYMENT-001', 'Partial payment demonstration.'
FROM invoices i
WHERE i.invoice_no = 'DEMO-INV-0001'
  AND NOT EXISTS (SELECT 1 FROM invoice_payment_records WHERE invoice_id = i.id);

COMMIT;

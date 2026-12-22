BEGIN;

INSERT INTO quotations (
  quotation_no, party_id, opportunity_id, status_code, language_code, currency_code,
  valid_until, payment_term_code, incoterm_code, delivery_estimate,
  terms_and_conditions, notes
)
SELECT
  'DEMO-QUO-0001', bp.id, o.id, 'SUBMITTED', 'en', 'USD',
  current_date + 30, 'NET_30', 'FOB', '25-35 days after booking',
  'Prices are subject to final confirmation and availability.',
  'Demonstration quotation for MVP validation.'
FROM business_parties bp
JOIN opportunities o ON o.opportunity_no = 'DEMO-OPP-0001'
WHERE bp.party_no = 'DEMO-CUS-0001'
  AND NOT EXISTS (SELECT 1 FROM quotations WHERE quotation_no = 'DEMO-QUO-0001');

INSERT INTO quotation_items (
  quotation_id, line_no, product_id, description, quantity, unit,
  unit_cost, unit_price, discount_percent, line_subtotal,
  line_discount, line_total, line_cost
)
SELECT q.id, 1, p.id, p.name, 1000, p.unit,
  6.50, 8.25, 0, 8250, 0, 8250, 6500
FROM quotations q
JOIN products p ON p.sku = 'DEMO-COF-001'
WHERE q.quotation_no = 'DEMO-QUO-0001'
  AND NOT EXISTS (SELECT 1 FROM quotation_items qi WHERE qi.quotation_id = q.id AND qi.line_no = 1);

INSERT INTO quotation_items (
  quotation_id, line_no, product_id, description, quantity, unit,
  unit_cost, unit_price, discount_percent, line_subtotal,
  line_discount, line_total, line_cost
)
SELECT q.id, 2, p.id, p.name, 500, p.unit,
  3.20, 4.50, 0, 2250, 0, 2250, 1600
FROM quotations q
JOIN products p ON p.sku = 'DEMO-SPC-001'
WHERE q.quotation_no = 'DEMO-QUO-0001'
  AND NOT EXISTS (SELECT 1 FROM quotation_items qi WHERE qi.quotation_id = q.id AND qi.line_no = 2);

UPDATE quotations q
SET subtotal = x.subtotal,
    cost_total = x.cost_total,
    grand_total = x.grand_total,
    gross_margin = x.grand_total - x.cost_total,
    gross_margin_percent = CASE WHEN x.grand_total = 0 THEN 0 ELSE ((x.grand_total - x.cost_total) / x.grand_total) * 100 END
FROM (
  SELECT quotation_id, SUM(line_subtotal) AS subtotal, SUM(line_cost) AS cost_total, SUM(line_total) AS grand_total
  FROM quotation_items GROUP BY quotation_id
) x
WHERE q.id = x.quotation_id AND q.quotation_no = 'DEMO-QUO-0001';

INSERT INTO quotation_approvals (quotation_id, approval_level, decision, comments)
SELECT q.id, 1, 'PENDING', 'Initial approval required for demonstration quotation.'
FROM quotations q
WHERE q.quotation_no = 'DEMO-QUO-0001'
  AND NOT EXISTS (SELECT 1 FROM quotation_approvals qa WHERE qa.quotation_id = q.id);

COMMIT;

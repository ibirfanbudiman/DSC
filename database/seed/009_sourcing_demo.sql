BEGIN;

INSERT INTO sourcing_requests (
  request_no, party_id, opportunity_id, status, required_date, target_currency, target_price, notes
)
SELECT 'DEMO-SRC-0001', bp.id, o.id, 'COMPARISON', current_date + 45, 'USD', 2.50,
       'Source organic coconut sugar suppliers for EU buyer.'
FROM business_parties bp
JOIN opportunities o ON o.opportunity_no = 'DEMO-OPP-0001'
WHERE bp.party_no = 'DEMO-CUS-0002'
  AND NOT EXISTS (SELECT 1 FROM sourcing_requests WHERE request_no = 'DEMO-SRC-0001');

INSERT INTO sourcing_request_items (
  sourcing_request_id, line_no, product_id, product_name, specification, quantity, unit, packaging, origin_country_code
)
SELECT sr.id, 1, p.id, p.name, 'Organic certificate preferred; export-grade quality.', 1000, 'kg', '20 kg bag', 'ID'
FROM sourcing_requests sr
JOIN products p ON p.sku = 'DEMO-CSG-001'
WHERE sr.request_no = 'DEMO-SRC-0001'
  AND NOT EXISTS (SELECT 1 FROM sourcing_request_items WHERE sourcing_request_id = sr.id AND line_no = 1);

INSERT INTO supplier_quotes (
  sourcing_request_id, supplier_id, quote_reference, currency_code, unit_price, total_price,
  moq, lead_time_days, payment_term_code, incoterm_code, valid_until, quality_notes, status
)
SELECT sr.id, bp.id, 'DEMO-SUP-QUOTE-001', 'USD', 2.10, 2100, 200, 21, 'NET_30', 'FOB', current_date + 21,
       'Organic product documentation available.', 'RECEIVED'
FROM sourcing_requests sr
JOIN business_parties bp ON bp.party_no = 'DEMO-SUP-0001'
WHERE sr.request_no = 'DEMO-SRC-0001'
  AND NOT EXISTS (SELECT 1 FROM supplier_quotes WHERE quote_reference = 'DEMO-SUP-QUOTE-001');

INSERT INTO sourcing_comparisons (sourcing_request_id, supplier_quote_id, price_rank, lead_time_rank, quality_rank, total_score, recommendation, is_recommended)
SELECT sr.id, sq.id, 1, 1, 1, 88.50, 'Recommended based on price, lead time, and available quality documents.', TRUE
FROM sourcing_requests sr
JOIN supplier_quotes sq ON sq.quote_reference = 'DEMO-SUP-QUOTE-001'
WHERE sr.request_no = 'DEMO-SRC-0001'
  AND NOT EXISTS (SELECT 1 FROM sourcing_comparisons WHERE supplier_quote_id = sq.id);

INSERT INTO supplier_ratings (supplier_id, quality_score, price_score, delivery_score, communication_score, overall_score, comments)
SELECT bp.id, 85, 90, 88, 92, 88.75, 'Demonstration supplier rating.'
FROM business_parties bp
WHERE bp.party_no = 'DEMO-SUP-0001'
  AND NOT EXISTS (SELECT 1 FROM supplier_ratings WHERE supplier_id = bp.id);

COMMIT;

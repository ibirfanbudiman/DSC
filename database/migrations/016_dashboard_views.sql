BEGIN;

CREATE OR REPLACE VIEW v_sales_pipeline AS
SELECT
  o.stage_code,
  os.name AS stage_name,
  COUNT(o.id)::INTEGER AS opportunity_count,
  COALESCE(SUM(o.expected_value), 0) AS pipeline_value,
  o.currency_code,
  COALESCE(SUM(o.expected_value * os.probability_percent / 100), 0) AS weighted_pipeline_value
FROM opportunities o
JOIN opportunity_stages os ON os.code = o.stage_code
WHERE o.stage_code NOT IN ('WON', 'LOST')
GROUP BY o.stage_code, os.name, o.currency_code, os.sequence_no
ORDER BY os.sequence_no;

CREATE OR REPLACE VIEW v_quotation_summary AS
SELECT
  q.status_code,
  qs.name AS status_name,
  q.currency_code,
  COUNT(q.id)::INTEGER AS quotation_count,
  COALESCE(SUM(q.grand_total), 0) AS quotation_value,
  COALESCE(SUM(q.gross_margin), 0) AS gross_margin
FROM quotations q
JOIN quotation_statuses qs ON qs.code = q.status_code
GROUP BY q.status_code, qs.name, q.currency_code, qs.sequence_no
ORDER BY qs.sequence_no;

CREATE OR REPLACE VIEW v_shipment_operations AS
SELECT
  s.mode,
  s.status_code,
  ss.name AS status_name,
  COUNT(s.id)::INTEGER AS shipment_count,
  COUNT(*) FILTER (WHERE s.eta < now() AND s.status_code NOT IN ('DELIVERED', 'CLOSED'))::INTEGER AS overdue_eta_count,
  COUNT(*) FILTER (WHERE s.status_code = 'DELAYED')::INTEGER AS delayed_count
FROM shipments s
JOIN shipment_statuses ss ON ss.code = s.status_code
GROUP BY s.mode, s.status_code, ss.name, ss.sequence_no
ORDER BY s.mode, ss.sequence_no;

CREATE OR REPLACE VIEW v_ar_aging AS
SELECT
  i.party_id,
  bp.party_no,
  bp.legal_name,
  i.currency_code,
  COUNT(i.id)::INTEGER AS invoice_count,
  COALESCE(SUM(i.outstanding_total), 0) AS outstanding_total,
  COALESCE(SUM(i.outstanding_total) FILTER (WHERE current_date <= i.due_date), 0) AS current_amount,
  COALESCE(SUM(i.outstanding_total) FILTER (WHERE current_date - i.due_date BETWEEN 1 AND 30), 0) AS days_1_30,
  COALESCE(SUM(i.outstanding_total) FILTER (WHERE current_date - i.due_date BETWEEN 31 AND 60), 0) AS days_31_60,
  COALESCE(SUM(i.outstanding_total) FILTER (WHERE current_date - i.due_date BETWEEN 61 AND 90), 0) AS days_61_90,
  COALESCE(SUM(i.outstanding_total) FILTER (WHERE current_date - i.due_date > 90), 0) AS days_over_90
FROM invoices i
JOIN business_parties bp ON bp.id = i.party_id
WHERE i.outstanding_total > 0
  AND i.status_code NOT IN ('CANCELLED', 'PAID')
GROUP BY i.party_id, bp.party_no, bp.legal_name, i.currency_code;

CREATE OR REPLACE VIEW v_customer_portal_shipments AS
SELECT
  s.party_id,
  bp.party_no,
  bp.legal_name,
  s.shipment_no,
  s.mode,
  s.status_code,
  ss.name AS status_name,
  s.bl_awb_no,
  s.origin_location,
  s.destination_location,
  s.etd,
  s.eta,
  s.atd,
  s.ata,
  s.updated_at
FROM shipments s
JOIN business_parties bp ON bp.id = s.party_id
JOIN shipment_statuses ss ON ss.code = s.status_code;

CREATE OR REPLACE VIEW v_management_kpi AS
SELECT
  (SELECT COUNT(*) FROM leads WHERE status_code NOT IN ('CONVERTED', 'LOST'))::INTEGER AS active_leads,
  (SELECT COUNT(*) FROM opportunities WHERE stage_code NOT IN ('WON', 'LOST'))::INTEGER AS active_opportunities,
  (SELECT COALESCE(SUM(expected_value), 0) FROM opportunities WHERE stage_code NOT IN ('WON', 'LOST')) AS open_pipeline_value,
  (SELECT COUNT(*) FROM quotations WHERE status_code IN ('SUBMITTED', 'NEGOTIATION', 'APPROVED', 'SENT'))::INTEGER AS active_quotations,
  (SELECT COUNT(*) FROM shipments WHERE status_code NOT IN ('DELIVERED', 'CLOSED'))::INTEGER AS active_shipments,
  (SELECT COUNT(*) FROM shipments WHERE status_code = 'DELAYED')::INTEGER AS delayed_shipments,
  (SELECT COALESCE(SUM(outstanding_total), 0) FROM invoices WHERE outstanding_total > 0 AND status_code NOT IN ('CANCELLED', 'PAID')) AS outstanding_receivable,
  (SELECT COUNT(*) FROM customer_tickets WHERE status IN ('OPEN', 'IN_PROGRESS', 'WAITING_CUSTOMER'))::INTEGER AS open_customer_tickets;

COMMIT;

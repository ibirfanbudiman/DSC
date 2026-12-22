import express from 'express';
import pg from 'pg';

const { Pool } = pg;
const app = express();
const port = Number(process.env.API_PORT || 3000);
const pool = new Pool({
  host: process.env.DB_HOST || 'postgres',
  port: Number(process.env.DB_PORT || 5432),
  database: process.env.DB_DATABASE || 'mybos',
  user: process.env.DB_USER || 'mybos_app',
  password: process.env.DB_PASSWORD || 'change-me-local-only',
});

app.use(express.json());

app.get('/health', async (_req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ service: 'mybos-api', status: 'ok', database: 'ok' });
  } catch (error) {
    res.status(503).json({ service: 'mybos-api', status: 'degraded', database: 'unavailable', error: error.message });
  }
});

app.get('/api/v1/customer/:partyNo/shipments', async (req, res) => {
  const result = await pool.query(
    'SELECT * FROM v_customer_portal_shipments WHERE party_no = $1 ORDER BY updated_at DESC',
    [req.params.partyNo],
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/customer/:partyNo/invoices', async (req, res) => {
  const result = await pool.query(
    `SELECT i.invoice_no, i.status_code, ist.name AS status_name, i.currency_code,
            i.issue_date, i.due_date, i.grand_total, i.paid_total, i.outstanding_total
       FROM invoices i JOIN business_parties bp ON bp.id = i.party_id
       JOIN invoice_statuses ist ON ist.code = i.status_code
      WHERE bp.party_no = $1 ORDER BY i.issue_date DESC`,
    [req.params.partyNo],
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/customer/:partyNo/documents', async (req, res) => {
  const result = await pool.query(
    `SELECT d.document_type, d.document_name, d.storage_key, d.uploaded_at,
            d.quotation_id, d.shipment_id, d.invoice_id
       FROM portal_documents d JOIN business_parties bp ON bp.id = d.party_id
      WHERE bp.party_no = $1 AND d.visibility = 'CUSTOMER'
      ORDER BY d.uploaded_at DESC`,
    [req.params.partyNo],
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/customer/:partyNo/tickets', async (req, res) => {
  const result = await pool.query(
    `SELECT t.ticket_no, t.category, t.priority, t.subject, t.description,
            t.status, t.opened_at, t.updated_at, s.shipment_no, i.invoice_no
       FROM customer_tickets t JOIN business_parties bp ON bp.id = t.party_id
       LEFT JOIN shipments s ON s.id = t.shipment_id
       LEFT JOIN invoices i ON i.id = t.invoice_id
      WHERE bp.party_no = $1 ORDER BY t.updated_at DESC`,
    [req.params.partyNo],
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/parties', async (req, res) => {
  const search = String(req.query.search || '').trim();
  const result = await pool.query(
    `SELECT party_no, party_type, legal_name, country_code, preferred_language,
            default_currency, status, created_at, updated_at
       FROM business_parties
      WHERE ($1 = '' OR party_no ILIKE '%' || $1 || '%' OR legal_name ILIKE '%' || $1 || '%')
      ORDER BY legal_name`,
    [search],
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/parties/:partyNo', async (req, res) => {
  const result = await pool.query(
    `SELECT p.party_no, p.party_type, p.legal_name, p.country_code,
            p.preferred_language, p.default_currency, p.status,
            COALESCE(json_agg(json_build_object(
              'full_name', c.full_name, 'job_title', c.job_title,
              'email', c.email, 'phone', c.phone, 'is_primary', c.is_primary
            ) ORDER BY c.is_primary DESC, c.full_name)
            FILTER (WHERE c.id IS NOT NULL), '[]'::json) AS contacts
       FROM business_parties p
       LEFT JOIN party_contacts c ON c.party_id = p.id AND c.is_active = TRUE
      WHERE p.party_no = $1
      GROUP BY p.id`,
    [req.params.partyNo],
  );
  if (!result.rowCount) return res.status(404).json({ error: 'Customer not found' });
  res.json({ data: result.rows[0] });
});

app.get('/api/v1/products', async (req, res) => {
  const result = await pool.query(
    `SELECT p.sku, p.name, c.code AS category_code, c.name AS category_name,
            p.origin_country_code, p.unit, p.packaging, p.moq,
            p.default_currency, p.standard_cost, p.standard_price, p.status
       FROM products p
       LEFT JOIN product_categories c ON c.id = p.category_id
      WHERE ($1 = '' OR p.sku ILIKE '%' || $1 || '%' OR p.name ILIKE '%' || $1 || '%')
      ORDER BY p.name`,
    [String(req.query.search || '').trim()],
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/leads', async (req, res) => {
  const result = await pool.query(
    `SELECT l.lead_no, l.lead_type, l.company_name, l.contact_name, l.email, l.phone,
            l.country_code, c.name AS country_name, l.source_code, ls.name AS source_name,
            l.status_code, ls.name AS status_name, l.next_action, l.next_action_at,
            l.created_at, l.updated_at
       FROM leads l
       LEFT JOIN countries c ON c.code = l.country_code
       JOIN lead_statuses ls ON ls.code = l.status_code
      WHERE ($1 = '' OR l.lead_no ILIKE '%' || $1 || '%' OR l.company_name ILIKE '%' || $1 || '%'
             OR l.contact_name ILIKE '%' || $1 || '%')
      ORDER BY l.updated_at DESC`,
    [String(req.query.search || '').trim()],
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/opportunities', async (_req, res) => {
  const result = await pool.query(
    `SELECT o.opportunity_no, o.name, bp.party_no, bp.legal_name,
            o.stage_code, s.name AS stage_name, s.probability_percent,
            o.expected_value, o.currency_code, o.expected_close_date,
            o.next_action, o.next_action_at, o.created_at, o.updated_at
       FROM opportunities o
       LEFT JOIN business_parties bp ON bp.id = o.party_id
       JOIN opportunity_stages s ON s.code = o.stage_code
      ORDER BY o.updated_at DESC`,
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/leads/:leadNo', async (req, res) => {
  const result = await pool.query(
    `SELECT l.*, ls.name AS status_name, src.name AS source_name,
            COALESCE(json_agg(a ORDER BY a.activity_at DESC)
              FILTER (WHERE a.id IS NOT NULL), '[]'::json) AS activities
       FROM leads l
       JOIN lead_statuses ls ON ls.code = l.status_code
       LEFT JOIN lead_sources src ON src.code = l.source_code
       LEFT JOIN activities a ON a.lead_id = l.id
      WHERE l.lead_no = $1
      GROUP BY l.id, ls.name, src.name`,
    [req.params.leadNo],
  );
  if (!result.rowCount) return res.status(404).json({ error: 'Lead not found' });
  res.json({ data: result.rows[0] });
});

app.get('/api/v1/quotations', async (req, res) => {
  const result = await pool.query(
    `SELECT q.quotation_no, q.version_no, bp.party_no, bp.legal_name,
            q.status_code, qs.name AS status_name, q.language_code, q.currency_code,
            q.issue_date, q.valid_until, q.grand_total, q.gross_margin,
            q.gross_margin_percent, q.payment_term_code, q.incoterm_code,
            q.created_at, q.updated_at
       FROM quotations q
       JOIN business_parties bp ON bp.id = q.party_id
       JOIN quotation_statuses qs ON qs.code = q.status_code
      WHERE ($1 = '' OR q.quotation_no ILIKE '%' || $1 || '%' OR bp.party_no ILIKE '%' || $1 || '%'
             OR bp.legal_name ILIKE '%' || $1 || '%' OR q.status_code = $1)
      ORDER BY q.updated_at DESC`,
    [String(req.query.search || '').trim()],
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/quotations/:quotationNo', async (req, res) => {
  const result = await pool.query(
    `SELECT q.*, bp.party_no, bp.legal_name, qs.name AS status_name,
            COALESCE(json_agg(DISTINCT jsonb_build_object(
              'line_no', qi.line_no, 'description', qi.description,
              'quantity', qi.quantity, 'unit', qi.unit, 'unit_price', qi.unit_price,
              'line_total', qi.line_total, 'line_cost', qi.line_cost
            )) FILTER (WHERE qi.id IS NOT NULL), '[]'::json) AS items,
            COALESCE(json_agg(DISTINCT jsonb_build_object(
              'approval_level', qa.approval_level, 'decision', qa.decision,
              'comments', qa.comments, 'decided_at', qa.decided_at
            )) FILTER (WHERE qa.id IS NOT NULL), '[]'::json) AS approvals
       FROM quotations q
       JOIN business_parties bp ON bp.id = q.party_id
       JOIN quotation_statuses qs ON qs.code = q.status_code
       LEFT JOIN quotation_items qi ON qi.quotation_id = q.id
       LEFT JOIN quotation_approvals qa ON qa.quotation_id = q.id
      WHERE q.quotation_no = $1
      GROUP BY q.id, bp.party_no, bp.legal_name, qs.name`,
    [req.params.quotationNo],
  );
  if (!result.rowCount) return res.status(404).json({ error: 'Quotation not found' });
  res.json({ data: result.rows[0] });
});

app.get('/api/v1/shipments', async (req, res) => {
  const result = await pool.query(
    `SELECT s.shipment_no, bp.party_no, bp.legal_name, s.mode, s.status_code,
            ss.name AS status_name, s.bl_awb_no, s.booking_no, s.carrier_name,
            s.origin_port_code, s.destination_port_code, s.etd, s.eta, s.atd, s.ata,
            s.created_at, s.updated_at
       FROM shipments s
       LEFT JOIN business_parties bp ON bp.id = s.party_id
       JOIN shipment_statuses ss ON ss.code = s.status_code
      WHERE ($1 = '' OR s.shipment_no ILIKE '%' || $1 || '%' OR s.bl_awb_no ILIKE '%' || $1 || '%'
             OR bp.party_no ILIKE '%' || $1 || '%')
      ORDER BY s.updated_at DESC`,
    [String(req.query.search || '').trim()],
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/shipments/:shipmentNo', async (req, res) => {
  const result = await pool.query(
    `SELECT s.*, bp.party_no, bp.legal_name, ss.name AS status_name,
            COALESCE(json_agg(DISTINCT jsonb_build_object(
              'unit_type', su.unit_type, 'unit_no', su.unit_no,
              'quantity', su.quantity, 'gross_weight_kg', su.gross_weight_kg,
              'volume_cbm', su.volume_cbm, 'description', su.description
            )) FILTER (WHERE su.id IS NOT NULL), '[]'::json) AS units,
            COALESCE(json_agg(DISTINCT jsonb_build_object(
              'milestone_code', sm.milestone_code, 'milestone_name', sm.milestone_name,
              'planned_at', sm.planned_at, 'actual_at', sm.actual_at,
              'status', sm.status, 'notes', sm.notes
            )) FILTER (WHERE sm.id IS NOT NULL), '[]'::json) AS milestones
       FROM shipments s
       LEFT JOIN business_parties bp ON bp.id = s.party_id
       JOIN shipment_statuses ss ON ss.code = s.status_code
       LEFT JOIN shipment_units su ON su.shipment_id = s.id
       LEFT JOIN shipment_milestones sm ON sm.shipment_id = s.id
      WHERE s.shipment_no = $1
      GROUP BY s.id, bp.party_no, bp.legal_name, ss.name`,
    [req.params.shipmentNo],
  );
  if (!result.rowCount) return res.status(404).json({ error: 'Shipment not found' });
  res.json({ data: result.rows[0] });
});

app.get('/api/v1/invoices', async (req, res) => {
  const result = await pool.query(
    `SELECT i.invoice_no, bp.party_no, bp.legal_name, i.invoice_type,
            i.status_code, ist.name AS status_name, i.currency_code,
            i.issue_date, i.due_date, i.grand_total, i.paid_total,
            i.outstanding_total, GREATEST(current_date - i.due_date, 0) AS days_overdue,
            i.created_at, i.updated_at
       FROM invoices i
       JOIN business_parties bp ON bp.id = i.party_id
       JOIN invoice_statuses ist ON ist.code = i.status_code
      WHERE ($1 = '' OR i.invoice_no ILIKE '%' || $1 || '%' OR bp.party_no ILIKE '%' || $1 || '%'
             OR i.status_code = $1)
      ORDER BY i.due_date, i.updated_at DESC`,
    [String(req.query.search || '').trim()],
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/invoices/:invoiceNo', async (req, res) => {
  const result = await pool.query(
    `SELECT i.*, bp.party_no, bp.legal_name, ist.name AS status_name,
            COALESCE(json_agg(DISTINCT jsonb_build_object(
              'line_no', ii.line_no, 'description', ii.description,
              'quantity', ii.quantity, 'unit', ii.unit, 'unit_price', ii.unit_price,
              'line_total', ii.line_total
            )) FILTER (WHERE ii.id IS NOT NULL), '[]'::json) AS items,
            COALESCE(json_agg(DISTINCT jsonb_build_object(
              'payment_date', ip.payment_date, 'amount', ip.amount,
              'currency_code', ip.currency_code, 'reference_no', ip.reference_no
            )) FILTER (WHERE ip.id IS NOT NULL), '[]'::json) AS payments
       FROM invoices i
       JOIN business_parties bp ON bp.id = i.party_id
       JOIN invoice_statuses ist ON ist.code = i.status_code
       LEFT JOIN invoice_items ii ON ii.invoice_id = i.id
       LEFT JOIN invoice_payment_records ip ON ip.invoice_id = i.id
      WHERE i.invoice_no = $1
      GROUP BY i.id, bp.party_no, bp.legal_name, ist.name`,
    [req.params.invoiceNo],
  );
  if (!result.rowCount) return res.status(404).json({ error: 'Invoice not found' });
  res.json({ data: result.rows[0] });
});

app.get('/api/v1/ar/aging', async (_req, res) => {
  const result = await pool.query(
    `SELECT bp.party_no, bp.legal_name, i.currency_code,
            SUM(i.outstanding_total) AS outstanding_total,
            SUM(CASE WHEN current_date <= i.due_date THEN i.outstanding_total ELSE 0 END) AS current_amount,
            SUM(CASE WHEN current_date - i.due_date BETWEEN 1 AND 30 THEN i.outstanding_total ELSE 0 END) AS days_1_30,
            SUM(CASE WHEN current_date - i.due_date BETWEEN 31 AND 60 THEN i.outstanding_total ELSE 0 END) AS days_31_60,
            SUM(CASE WHEN current_date - i.due_date > 60 THEN i.outstanding_total ELSE 0 END) AS over_60
       FROM invoices i JOIN business_parties bp ON bp.id = i.party_id
      WHERE i.outstanding_total > 0 AND i.status_code <> 'CANCELLED'
      GROUP BY bp.party_no, bp.legal_name, i.currency_code
      ORDER BY outstanding_total DESC`,
  );
  res.json({ data: result.rows });
});

app.get('/api/v1/kpi/management', async (_req, res) => {
  const result = await pool.query('SELECT * FROM v_management_kpi');
  res.json({ data: result.rows[0] || {} });
});

app.listen(port, '0.0.0.0', () => console.log(`MyBOS API listening on port ${port}`));

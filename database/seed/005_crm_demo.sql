BEGIN;

INSERT INTO business_parties (party_no, party_type, legal_name, country_code, preferred_language, default_currency)
VALUES
  ('DEMO-CUS-0001', 'CUSTOMER', 'Demo Pacific Foods Inc.', 'US', 'en', 'USD'),
  ('DEMO-CUS-0002', 'CUSTOMER', 'Demo Europa Trading GmbH', 'DE', 'en', 'EUR'),
  ('DEMO-SUP-0001', 'SUPPLIER', 'Demo Nusantara Commodities', 'ID', 'id', 'USD')
ON CONFLICT (party_no) DO NOTHING;

INSERT INTO party_contacts (party_id, full_name, job_title, email, phone, is_primary)
SELECT bp.id, v.full_name, v.job_title, v.email, v.phone, TRUE
FROM (VALUES
  ('DEMO-CUS-0001', 'Michael Carter', 'Procurement Manager', 'michael.carter@example.demo', '+1-310-555-0101'),
  ('DEMO-CUS-0002', 'Anna Weber', 'Import Manager', 'anna.weber@example.demo', '+49-30-555-0102'),
  ('DEMO-SUP-0001', 'Budi Santoso', 'Export Manager', 'budi.santoso@example.demo', '+62-21-555-0103')
) AS v(party_no, full_name, job_title, email, phone)
JOIN business_parties bp ON bp.party_no = v.party_no
WHERE NOT EXISTS (
  SELECT 1 FROM party_contacts pc WHERE pc.party_id = bp.id AND pc.email = v.email
);

INSERT INTO leads (lead_no, lead_type, company_name, contact_name, email, phone, country_code, source_code, status_code, notes, next_action, next_action_at)
VALUES
  ('DEMO-LEAD-0001', 'COMPANY', 'Demo North America Buyer', 'Robert Smith', 'robert.smith@example.demo', '+1-415-555-0104', 'US', 'EXHIBITION', 'CONTACTED', 'Interested in Indonesian coffee and spices.', 'Send product catalog and initial quotation', now() + interval '2 days'),
  ('DEMO-LEAD-0002', 'COMPANY', 'Demo EU Organic Importer', 'Sophie Martin', 'sophie.martin@example.demo', '+33-1-555-0105', 'DE', 'WEBSITE', 'DATA_COMPLETED', 'Requested organic coconut sugar sourcing options.', 'Prepare supplier comparison', now() + interval '1 day')
ON CONFLICT (lead_no) DO NOTHING;

INSERT INTO opportunities (opportunity_no, name, party_id, lead_id, stage_code, expected_value, currency_code, expected_close_date, next_action, next_action_at, requirements)
SELECT 'DEMO-OPP-0001', 'Demo Coffee and Spices Supply', bp.id, l.id, 'PROPOSAL', 25000, 'USD', current_date + 30, 'Submit bilingual quotation', now() + interval '3 days', 'Arabica coffee and ground cinnamon for US buyer'
FROM business_parties bp, leads l
WHERE bp.party_no = 'DEMO-CUS-0001' AND l.lead_no = 'DEMO-LEAD-0001'
  AND NOT EXISTS (SELECT 1 FROM opportunities WHERE opportunity_no = 'DEMO-OPP-0001');

COMMIT;

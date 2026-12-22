BEGIN;

INSERT INTO shipments (
  shipment_no, party_id, quotation_id, opportunity_id, mode, status_code, bl_awb_no,
  booking_no, carrier_name, vessel_flight_no, origin_port_code, destination_port_code,
  etd, eta, notes
)
SELECT
  'DEMO-SHP-0001', bp.id, q.id, o.id, 'OCEAN_FREIGHT', 'IN_TRANSIT', 'DEMO-BL-0001',
  'DEMO-BOOK-0001', 'Demo Ocean Carrier', 'MV Demo Pacific 01', 'IDTPP', 'USLAX',
  now() - interval '4 days', now() + interval '14 days', 'Demonstration ocean shipment.'
FROM business_parties bp
JOIN quotations q ON q.quotation_no = 'DEMO-QUO-0001'
JOIN opportunities o ON o.opportunity_no = 'DEMO-OPP-0001'
WHERE bp.party_no = 'DEMO-CUS-0001'
  AND NOT EXISTS (SELECT 1 FROM shipments WHERE shipment_no = 'DEMO-SHP-0001');

INSERT INTO shipment_units (shipment_id, unit_type, unit_no, package_type, quantity, gross_weight_kg, volume_cbm, description)
SELECT s.id, 'CONTAINER', 'DEMO-CNTR-001', '40HC', 1, 18500, 58, 'Coffee and spices cargo'
FROM shipments s
WHERE s.shipment_no = 'DEMO-SHP-0001'
  AND NOT EXISTS (SELECT 1 FROM shipment_units WHERE shipment_id = s.id);

INSERT INTO shipment_milestones (shipment_id, milestone_code, milestone_name, planned_at, actual_at, status, notes)
SELECT s.id, v.code, v.name, v.planned_at, v.actual_at, v.status, v.notes
FROM shipments s
CROSS JOIN (VALUES
  ('RFQ', 'RFQ', now() - interval '20 days', now() - interval '20 days', 'COMPLETED', 'RFQ received.'),
  ('BOOKING_CONFIRMED', 'Booking Confirmed', now() - interval '14 days', now() - interval '13 days', 'COMPLETED', 'Booking confirmed.'),
  ('CARGO_RECEIVED', 'Cargo Received', now() - interval '8 days', now() - interval '7 days', 'COMPLETED', 'Cargo received at origin.'),
  ('DOCUMENTS_COMPLETED', 'Documents Completed', now() - interval '6 days', now() - interval '5 days', 'COMPLETED', 'Shipping documents completed.'),
  ('DEPARTED', 'Departed', now() - interval '4 days', now() - interval '4 days', 'COMPLETED', 'Vessel departed.'),
  ('IN_TRANSIT', 'In Transit', now(), now(), 'COMPLETED', 'Shipment is in transit.'),
  ('ARRIVED', 'Arrived', now() + interval '14 days', NULL, 'PENDING', 'Awaiting arrival.'),
  ('DELIVERED', 'Delivered', now() + interval '18 days', NULL, 'PENDING', 'Awaiting delivery.')
) AS v(code, name, planned_at, actual_at, status, notes)
WHERE s.shipment_no = 'DEMO-SHP-0001'
  AND NOT EXISTS (
    SELECT 1 FROM shipment_milestones sm
    WHERE sm.shipment_id = s.id AND sm.milestone_code = v.code
  );

INSERT INTO shipment_costs (shipment_id, cost_type, description, amount, currency_code, is_billable)
SELECT s.id, 'OCEAN_FREIGHT', 'Demonstration ocean freight cost', 3200, 'USD', TRUE
FROM shipments s
WHERE s.shipment_no = 'DEMO-SHP-0001'
  AND NOT EXISTS (SELECT 1 FROM shipment_costs WHERE shipment_id = s.id);

INSERT INTO shipment_notifications (shipment_id, notification_type, recipient_email, scheduled_at)
SELECT s.id, v.notification_type, 'michael.carter@example.demo', v.scheduled_at
FROM shipments s
CROSS JOIN (VALUES
  ('ETA', now() + interval '12 days'),
  ('ARRIVAL', now() + interval '14 days'),
  ('DELIVERY', now() + interval '18 days')
) AS v(notification_type, scheduled_at)
WHERE s.shipment_no = 'DEMO-SHP-0001'
  AND NOT EXISTS (
    SELECT 1 FROM shipment_notifications sn
    WHERE sn.shipment_id = s.id AND sn.notification_type = v.notification_type
  );

COMMIT;

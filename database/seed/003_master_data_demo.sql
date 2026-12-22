BEGIN;

INSERT INTO currencies (code, name, symbol) VALUES
  ('USD', 'United States Dollar', '$'),
  ('EUR', 'Euro', '€'),
  ('CAD', 'Canadian Dollar', 'C$'),
  ('CNY', 'Chinese Yuan', '¥'),
  ('IDR', 'Indonesian Rupiah', 'Rp')
ON CONFLICT (code) DO NOTHING;

INSERT INTO countries (code, name, region) VALUES
  ('US', 'United States', 'North America'),
  ('ID', 'Indonesia', 'Asia'),
  ('CA', 'Canada', 'North America'),
  ('CN', 'China', 'Asia'),
  ('DE', 'Germany', 'European Union'),
  ('NL', 'Netherlands', 'European Union')
ON CONFLICT (code) DO NOTHING;

INSERT INTO ports (code, name, country_code, port_type) VALUES
  ('USLAX', 'Port of Los Angeles', 'US', 'SEA'),
  ('USLGB', 'Port of Long Beach', 'US', 'SEA'),
  ('IDTPP', 'Tanjung Priok', 'ID', 'SEA'),
  ('IDCGK', 'Soekarno-Hatta International Airport', 'ID', 'AIR'),
  ('NLRTM', 'Port of Rotterdam', 'NL', 'SEA')
ON CONFLICT (code) DO NOTHING;

INSERT INTO payment_terms (code, name, days_due) VALUES
  ('PREPAID', 'Prepaid', 0),
  ('NET_15', 'Net 15 Days', 15),
  ('NET_30', 'Net 30 Days', 30),
  ('NET_45', 'Net 45 Days', 45)
ON CONFLICT (code) DO NOTHING;

INSERT INTO incoterms (code, name, mode) VALUES
  ('EXW', 'Ex Works', 'ANY'),
  ('FOB', 'Free On Board', 'SEA'),
  ('CIF', 'Cost Insurance and Freight', 'SEA'),
  ('CFR', 'Cost and Freight', 'SEA'),
  ('DAP', 'Delivered at Place', 'ANY'),
  ('DDP', 'Delivered Duty Paid', 'ANY')
ON CONFLICT (code) DO NOTHING;

INSERT INTO product_categories (code, name) VALUES
  ('COFFEE', 'Coffee'),
  ('SPICES', 'Spices'),
  ('SUPPLEMENTS', 'Supplements and Vitamins'),
  ('COCONUT_SUGAR', 'Coconut Sugar'),
  ('PALM_SUGAR', 'Palm Sugar'),
  ('PROCESSED', 'Processed Indonesian Products')
ON CONFLICT (code) DO NOTHING;

INSERT INTO products (sku, name, category_id, description, origin_country_code, unit, packaging, moq, default_currency, standard_cost, standard_price)
SELECT v.sku, v.name, pc.id, v.description, 'ID', v.unit, v.packaging, v.moq, 'USD', v.cost, v.price
FROM (VALUES
  ('DEMO-COF-001', 'Arabica Coffee Beans', 'COFFEE', 'Arabica coffee beans, export grade', 'kg', '60 kg bag', 600, 6.50, 8.25),
  ('DEMO-SPC-001', 'Ground Cinnamon', 'SPICES', 'Ground cinnamon for wholesale sourcing', 'kg', '25 kg bag', 250, 3.20, 4.50),
  ('DEMO-SUP-001', 'Vitamin Supplement', 'SUPPLEMENTS', 'Finished vitamin supplement product', 'carton', 'Retail carton', 100, 4.00, 6.50),
  ('DEMO-CSG-001', 'Organic Coconut Sugar', 'COCONUT_SUGAR', 'Organic coconut sugar', 'kg', '20 kg bag', 200, 2.10, 3.40),
  ('DEMO-PSG-001', 'Palm Sugar Blocks', 'PALM_SUGAR', 'Processed palm sugar blocks', 'kg', '10 kg carton', 100, 1.80, 2.90)
) AS v(sku, name, category_code, description, unit, packaging, moq, cost, price)
JOIN product_categories pc ON pc.code = v.category_code
ON CONFLICT (sku) DO NOTHING;

INSERT INTO services (code, name, service_type) VALUES
  ('AIR_FREIGHT', 'Air Freight', 'AIR_FREIGHT'),
  ('OCEAN_FREIGHT', 'Ocean Freight', 'OCEAN_FREIGHT'),
  ('DRAYAGE', 'US Interstate Drayage', 'DRAYAGE')
ON CONFLICT (code) DO NOTHING;

INSERT INTO lead_sources (code, name) VALUES
  ('WEBSITE', 'Website'),
  ('EMAIL', 'Email'),
  ('FLYER', 'Flyer'),
  ('EXHIBITION', 'Exhibition'),
  ('BUSINESS_RELATION', 'Business Relation'),
  ('REFERRAL', 'Referral'),
  ('OTHER', 'Other')
ON CONFLICT (code) DO NOTHING;

INSERT INTO lead_statuses (code, name, sequence_no, is_terminal) VALUES
  ('SEARCH', 'Search', 10, FALSE),
  ('INPUT', 'Input Lead', 20, FALSE),
  ('CONTACTED', 'Contacted', 30, FALSE),
  ('DATA_COMPLETED', 'Data Completed', 40, FALSE),
  ('CONVERTED', 'Converted', 90, TRUE),
  ('LOST', 'Lost', 100, TRUE)
ON CONFLICT (code) DO NOTHING;

INSERT INTO activity_types (code, name) VALUES
  ('CALL', 'Phone Call'),
  ('EMAIL', 'Email'),
  ('MEETING', 'Meeting'),
  ('VISIT', 'Visit'),
  ('FOLLOW_UP', 'Follow-up'),
  ('NOTE', 'Note')
ON CONFLICT (code) DO NOTHING;

INSERT INTO app_settings (setting_key, setting_value, description) VALUES
  ('default_currency', 'USD', 'Default transaction currency'),
  ('quotation_validity_days', '30', 'Default quotation validity'),
  ('customer_portal_enabled', 'true', 'Enable customer portal foundation'),
  ('demo_data_enabled', 'true', 'Development environment contains demo data')
ON CONFLICT (setting_key) DO NOTHING;

COMMIT;

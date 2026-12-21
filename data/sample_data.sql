-- Sample data for the Repair Shop Management System. ALL DATA IS MADE UP.
-- Run this ONCE, on an EMPTY database (right after schema.sql).
-- Ids are not typed: SQLite numbers rows 1, 2, 3... in the order they are inserted,
-- so the numbers used in the foreign keys below rely on that order.
-- Money is in cents: 350000 = LKR 3,500.00.

-- ==================== customers (ids 1-5) ====================
INSERT INTO customers (full_name, phone, email, address) VALUES
('Nimal Perera',     '0771000001', 'nimal@example.com',  'Wattala'),
('Kasun Fernando',   '0772000002', NULL,                 'Ja-Ela'),
('Priya Sivakumar',  '0773000003', 'priya@example.com',  'Negombo'),
('Ayesha Rahman',    '0774000004', 'ayesha@example.com', 'Colombo 10'),
('Dilan Jayasuriya', '0775000005', NULL,                 'Kelaniya');   -- has no devices

-- ==================== devices (ids 1-6) ====================
INSERT INTO devices (customer_id, device_type, brand, model, serial_number) VALUES
(1, 'Laptop',  'Lenovo',  'ThinkPad T470',   'SN-LEN-0001'),
(1, 'Mobile',  'Samsung', 'Galaxy A52',      '350000000000001'),
(2, 'Laptop',  'HP',      'ProBook 440 G5',  'SN-HP-0002'),
(3, 'Laptop',  'Dell',    'Inspiron 15',     'SN-DELL-0003'),
(4, 'Mobile',  'Apple',   'iPhone 11',       '350000000000002'),
(2, 'Desktop', 'Custom',  'Office PC',       NULL);

-- ==================== users (ids 1-5) ====================
INSERT INTO users (full_name, username, email, password_hash, role, phone, is_active) VALUES
('Shop Admin',    'admin',    'admin@example.com',    'hash-placeholder-1', 'Administrator', '0770000001', 1),
('Mala Silva',    'mala',     'mala@example.com',     'hash-placeholder-2', 'Manager',       '0770000002', 1),
('Ruwan Tech',    'ruwan',    NULL,                   'hash-placeholder-3', 'Technician',    '0770000003', 1),
('Sameera Tech',  'sameera',  NULL,                   'hash-placeholder-4', 'Technician',    '0770000004', 1),
('Nadeesha Desk', 'nadeesha', 'nadeesha@example.com', 'hash-placeholder-5', 'Front Desk',    '0770000005', 1);

-- ==================== service_types (ids 1-5) ====================
INSERT INTO service_types (service_name, description, default_price_cents, is_active) VALUES
('Diagnostic',           'Fault finding and estimate',          100000,  1),
('Windows Installation', 'Windows 11 Pro with drivers',         350000,  1),
('Laptop Cleaning',      'Fan and heat sink cleaning, new paste', 250000, 1),
('Screen Replacement',   'Labour for fitting a new screen',     400000,  1),
('Chip-level Repair',    'Motherboard component repair',       1200000,  1);

-- ==================== inventory_parts (ids 1-5) ====================
INSERT INTO inventory_parts (part_name, category, part_code, purchase_price_cents, selling_price_cents, minimum_stock) VALUES
('SSD 256GB',              'Storage',     'SSD-256-001', 800000,  950000,  3),
('DDR4 8GB RAM',           'Memory',      'RAM-8-001',   700000,  850000,  3),
('Laptop Keyboard HP 440', 'Keyboard',    'KB-HP440',    450000,  550000,  2),
('Laptop Charger 65W',     'Accessories', 'CHG-65W',     300000,  400000,  5),
('Samsung A52 Screen',     'Display',     NULL,         1800000, 2400000,  3);   -- no part code, low stock later

-- ==================== shop_settings (one row) ====================
INSERT INTO shop_settings (shop_name, address, phone, email, logo_path, currency) VALUES
('Sample Repair Shop', 'Wattala, Sri Lanka', '0770000000', 'shop@example.com', NULL, 'LKR');

-- ==================== repair_jobs (ids 1-4) ====================
-- job 1: finished and delivered | job 2: ready for collection | job 3: in progress | job 4: just received, no technician yet
INSERT INTO repair_jobs
(job_number, device_id, technician_id, problem_description, condition_on_receipt, physical_damage_notes,
 accessories_received, estimated_cost_cents, status, received_at, promised_at, completed_at, delivered_at, updated_at) VALUES
('JOB-0001', 1, 3,    'Slow start-up, needs a clean Windows install', 'Light scratches on the lid', NULL,
 'Charger',  600000,  'Delivered',            '2026-12-01 10:15:00', '2026-12-03 17:00:00', '2026-12-02 15:30:00', '2026-12-03 11:00:00', '2026-12-03 11:00:00'),
('JOB-0002', 3, 3,    'Several keyboard keys not working', 'Good condition', NULL,
 'None',     650000,  'Ready for Collection', '2026-12-10 10:00:00', '2026-12-13 17:00:00', '2026-12-12 14:00:00', NULL,                  '2026-12-12 14:30:00'),
('JOB-0003', 2, 4,    'Cracked screen after a fall', 'Cracked glass, phone still works', 'Dent on the bottom corner',
 'Phone case', 2800000, 'In Progress',        '2026-12-15 09:40:00', '2026-12-19 17:00:00', NULL,                  NULL,                  '2026-12-16 10:00:00'),
('JOB-0004', 4, NULL, 'Laptop does not charge', 'Worn keyboard', NULL,
 'None',     NULL,    'Received',             '2026-12-17 16:20:00', NULL,                  NULL,                  NULL,                  NULL);

-- ==================== repair_job_services (ids 1-5) ====================
INSERT INTO repair_job_services (repair_job_id, service_type_id, unit_price_cents, notes) VALUES
(1, 2, 350000, 'Windows 11 Pro installed'),
(1, 3, 250000, NULL),
(2, 1, 100000, 'Fault traced to the keyboard'),
(3, 4, 400000, 'Labour only'),
(4, 1, 100000, NULL);

-- ==================== repair_job_status_history (ids 1-13) ====================
INSERT INTO repair_job_status_history (repair_job_id, status, changed_by, notes, changed_at) VALUES
(1, 'Received',             5, 'Registered at the front desk', '2026-12-01 10:15:00'),
(1, 'Diagnosing',           3, NULL,                           '2026-12-01 11:00:00'),
(1, 'In Progress',          3, 'Customer approved the estimate', '2026-12-02 09:30:00'),
(1, 'Completed',            3, NULL,                           '2026-12-02 15:30:00'),
(1, 'Delivered',            5, 'Handed over to the customer', '2026-12-03 11:00:00'),
(2, 'Received',             5, NULL,                           '2026-12-10 10:00:00'),
(2, 'Waiting for Parts',    3, 'Keyboard ordered',             '2026-12-10 14:00:00'),
(2, 'In Progress',          3, 'Keyboard arrived',             '2026-12-12 09:00:00'),
(2, 'Completed',            3, NULL,                           '2026-12-12 14:00:00'),
(2, 'Ready for Collection', 5, 'Customer informed by phone',   '2026-12-12 14:30:00'),
(3, 'Received',             5, NULL,                           '2026-12-15 09:40:00'),
(3, 'In Progress',          4, NULL,                           '2026-12-16 10:00:00'),
(4, 'Received',             5, NULL,                           '2026-12-17 16:20:00');

-- ==================== warranties (id 1) ====================
INSERT INTO warranties (repair_job_id, warranty_number, start_date, duration_days, coverage_details) VALUES
(1, 'WR-0001', '2026-12-03', 30, 'Software and labour');

-- ==================== repair_job_parts (ids 1-2) ====================
INSERT INTO repair_job_parts (repair_job_id, part_id, quantity_used, selling_price_cents) VALUES
(2, 3, 1,  550000),
(3, 5, 1, 2400000);

-- ==================== stock_movements (ids 1-9) ====================
-- Stock exists ONLY as movements. Opening stock is entered as 'Stock In'.
INSERT INTO stock_movements (part_id, movement_type, quantity_change, repair_job_part_id, reference_note, created_by) VALUES
(1, 'Stock In',   10, NULL, 'Opening stock',            2),
(2, 'Stock In',   10, NULL, 'Opening stock',            2),
(3, 'Stock In',    5, NULL, 'Opening stock',            2),
(4, 'Stock In',   20, NULL, 'Opening stock',            2),
(5, 'Stock In',    3, NULL, 'Opening stock',            2),
(3, 'Stock Out',  -1, 1,    'Used on JOB-0002',         3),
(5, 'Stock Out',  -1, 2,    'Used on JOB-0003',         4),
(4, 'Stock Out',  -2, NULL, 'Sold over the counter',   5),
(2, 'Adjustment', -1, NULL, 'Damaged in storage',       2);

-- ==================== invoices (ids 1-3) ====================
-- Invoice 3 is a shop sale with no repair job. Totals are NOT stored: they are calculated from the items.
INSERT INTO invoices (invoice_number, customer_id, repair_job_id, discount_cents, invoice_date) VALUES
('INV-0001', 1, 1,    0,     '2026-12-03 11:00:00'),
('INV-0002', 2, 2,    50000, '2026-12-12 14:30:00'),
('INV-0003', 5, NULL, 0,     '2026-12-14 12:10:00');

-- ==================== invoice_items (ids 1-6) ====================
-- Service lines have only service_type_id, Part lines only part_id, Custom lines neither.
INSERT INTO invoice_items (invoice_id, item_type, service_type_id, part_id, description, quantity, unit_price_cents) VALUES
(1, 'Service', 2,    NULL, 'Windows Installation',     1, 350000),
(1, 'Service', 3,    NULL, 'Laptop Cleaning',          1, 250000),
(2, 'Part',    NULL, 3,    'Laptop Keyboard HP 440',   1, 550000),
(2, 'Service', 1,    NULL, 'Diagnostic',               1, 100000),
(3, 'Part',    NULL, 4,    'Laptop Charger 65W',       2, 400000),
(3, 'Custom',  NULL, NULL, 'Delivery charge',          1,  50000);

-- ==================== payments (ids 1-3) ====================
-- Invoice 1 is paid in full, invoice 2 is only partly paid, invoice 3 is paid in full.
INSERT INTO payments (invoice_id, amount_cents, payment_method, payment_date, received_by, reference_number) VALUES
(1, 600000, 'Cash', '2026-12-03 11:05:00', 5, NULL),
(2, 300000, 'Card', '2026-12-12 14:40:00', 5, 'CARD-5521'),
(3, 850000, 'Cash', '2026-12-14 12:12:00', 5, NULL);
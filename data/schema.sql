-- Repair Shop Management System: database schema (SQLite)
-- Rule: parent tables come before the tables that point to them.

-- ==================== 1. Customers and devices ====================

CREATE TABLE IF NOT EXISTS customers (
    id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT,
    address TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

CREATE TABLE IF NOT EXISTS devices (
    id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    device_type TEXT NOT NULL,
    brand TEXT NOT NULL,
    model TEXT NOT NULL,
    serial_number TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

-- ==================== 2. Tables with no foreign keys ====================

CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    username TEXT NOT NULL UNIQUE,           
    email TEXT,
    password_hash TEXT NOT NULL,              -- store a hash, never the real password
    role TEXT NOT NULL CHECK (role IN ('Administrator', 'Manager', 'Technician', 'Front Desk')),
    phone TEXT,
    is_active INTEGER NOT NULL CHECK (is_active IN (0, 1)),   -- 1 = active, 0 = disabled
    created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

CREATE TABLE IF NOT EXISTS service_types (
    id INTEGER PRIMARY KEY,
    service_name TEXT NOT NULL,
    description TEXT,
    default_price_cents INTEGER NOT NULL CHECK (default_price_cents >= 0),   -- money in whole cents, never negative
    is_active INTEGER NOT NULL CHECK (is_active IN (0, 1))
);

CREATE TABLE IF NOT EXISTS inventory_parts (
    id INTEGER PRIMARY KEY,
    part_name TEXT NOT NULL,
    category TEXT,
    part_code TEXT UNIQUE,                    -- optional, but a code that is used must be different
    purchase_price_cents INTEGER NOT NULL CHECK (purchase_price_cents >= 0),
    selling_price_cents INTEGER NOT NULL CHECK (selling_price_cents >= 0),
    minimum_stock INTEGER NOT NULL CHECK (minimum_stock >= 0),
    created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

CREATE TABLE IF NOT EXISTS shop_settings (
    id INTEGER PRIMARY KEY,
    shop_name TEXT NOT NULL,
    address TEXT,
    phone TEXT,
    email TEXT,
    logo_path TEXT,
    currency TEXT NOT NULL
);

-- ==================== 3. Repair management ====================

CREATE TABLE IF NOT EXISTS repair_jobs (
    id INTEGER PRIMARY KEY,
    job_number TEXT NOT NULL UNIQUE,
    device_id INTEGER NOT NULL REFERENCES devices(id),        -- required: every job is for a device
    technician_id INTEGER REFERENCES users(id),               -- optional: assigned later
    problem_description TEXT NOT NULL,
    condition_on_receipt TEXT,
    physical_damage_notes TEXT,
    accessories_received TEXT,
    estimated_cost_cents INTEGER CHECK (estimated_cost_cents >= 0),   -- optional; a missing value passes the check
    status TEXT NOT NULL CHECK (status IN (
        'Received', 'Diagnosing', 'Waiting for Approval', 'Waiting for Parts',
        'In Progress', 'Completed', 'Ready for Collection', 'Delivered', 'Cancelled'
    )),
    received_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
    promised_at TEXT,
    completed_at TEXT,
    delivered_at TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
    updated_at TEXT
);

CREATE TABLE IF NOT EXISTS repair_job_services (
    id INTEGER PRIMARY KEY,
    repair_job_id INTEGER NOT NULL REFERENCES repair_jobs(id),
    service_type_id INTEGER NOT NULL REFERENCES service_types(id),
    unit_price_cents INTEGER NOT NULL CHECK (unit_price_cents >= 0),   -- price at the time, kept even if the service price changes
    notes TEXT
);

CREATE TABLE IF NOT EXISTS repair_job_status_history (
    id INTEGER PRIMARY KEY,
    repair_job_id INTEGER NOT NULL REFERENCES repair_jobs(id),
    status TEXT NOT NULL CHECK (status IN (
        'Received', 'Diagnosing', 'Waiting for Approval', 'Waiting for Parts',
        'In Progress', 'Completed', 'Ready for Collection', 'Delivered', 'Cancelled'
    )),
    changed_by INTEGER NOT NULL REFERENCES users(id),
    notes TEXT,
    changed_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

CREATE TABLE IF NOT EXISTS warranties (
    id INTEGER PRIMARY KEY,
    repair_job_id INTEGER NOT NULL UNIQUE REFERENCES repair_jobs(id),   -- UNIQUE: at most one warranty per job
    warranty_number TEXT NOT NULL UNIQUE,
    start_date TEXT NOT NULL,
    duration_days INTEGER NOT NULL CHECK (duration_days > 0),            -- end date = start_date + duration_days (calculated, not stored)
    coverage_details TEXT
);

-- ==================== 4. Inventory ====================

CREATE TABLE IF NOT EXISTS repair_job_parts (
    id INTEGER PRIMARY KEY,
    repair_job_id INTEGER NOT NULL REFERENCES repair_jobs(id),
    part_id INTEGER NOT NULL REFERENCES inventory_parts(id),
    quantity_used INTEGER NOT NULL CHECK (quantity_used > 0),
    selling_price_cents INTEGER NOT NULL CHECK (selling_price_cents >= 0)   -- price quoted to the customer
);

CREATE TABLE IF NOT EXISTS stock_movements (
    id INTEGER PRIMARY KEY,
    part_id INTEGER NOT NULL REFERENCES inventory_parts(id),
    movement_type TEXT NOT NULL CHECK (movement_type IN ('Stock In', 'Stock Out', 'Adjustment', 'Return')),
    quantity_change INTEGER NOT NULL CHECK (quantity_change <> 0),         -- + adds stock, - removes stock; zero is meaningless
    repair_job_part_id INTEGER REFERENCES repair_job_parts(id),            -- optional: which job line used the stock
    reference_note TEXT,
    created_by INTEGER NOT NULL REFERENCES users(id),
    created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);
-- Current stock of a part = SUM(quantity_change) of its movements (not stored anywhere else).

-- ==================== 5. Sales and payments ====================

CREATE TABLE IF NOT EXISTS invoices (
    id INTEGER PRIMARY KEY,
    invoice_number TEXT NOT NULL UNIQUE,
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    repair_job_id INTEGER REFERENCES repair_jobs(id),                       -- optional: shop sales have no repair job
    discount_cents INTEGER NOT NULL DEFAULT 0 CHECK (discount_cents >= 0),
    invoice_date TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);
-- Invoice total = SUM(quantity * unit_price_cents) of its items - discount_cents (calculated, not stored).

CREATE TABLE IF NOT EXISTS invoice_items (
    id INTEGER PRIMARY KEY,
    invoice_id INTEGER NOT NULL REFERENCES invoices(id),
    item_type TEXT NOT NULL CHECK (item_type IN ('Service', 'Part', 'Custom')),
    service_type_id INTEGER REFERENCES service_types(id),
    part_id INTEGER REFERENCES inventory_parts(id),
    description TEXT NOT NULL,                                              -- copied at the time of sale
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_cents INTEGER NOT NULL CHECK (unit_price_cents >= 0),        -- copied at the time of sale
    -- Table rule: a Service has only service_type_id, a Part only part_id, a Custom item neither.
    CHECK (
        (item_type = 'Service' AND service_type_id IS NOT NULL AND part_id IS NULL) OR
        (item_type = 'Part'    AND part_id IS NOT NULL AND service_type_id IS NULL) OR
        (item_type = 'Custom'  AND service_type_id IS NULL AND part_id IS NULL)
    )
);

CREATE TABLE IF NOT EXISTS payments (
    id INTEGER PRIMARY KEY,
    invoice_id INTEGER NOT NULL REFERENCES invoices(id),
    amount_cents INTEGER NOT NULL CHECK (amount_cents > 0),
    payment_method TEXT NOT NULL CHECK (payment_method IN ('Cash', 'Card', 'Bank Transfer', 'Online Payment')),
    payment_date TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
    received_by INTEGER NOT NULL REFERENCES users(id),
    reference_number TEXT
);
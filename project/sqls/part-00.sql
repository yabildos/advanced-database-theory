CREATE TABLE departments (
    department_id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    location VARCHAR(255)
);
CREATE TABLE employees (
    employee_id INTEGER PRIMARY KEY,
    department_id INTEGER NOT NULL REFERENCES departments(department_id),
    name VARCHAR(100) NOT NULL,
    surname VARCHAR(100) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    phone VARCHAR(20)
);
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    surname VARCHAR(100) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'inactive', 'blocked'))
);
CREATE TABLE services (
    service_id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    availability BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE TABLE tariff_plans (
    tariff_plan_id INTEGER PRIMARY KEY,
    service_id INTEGER NOT NULL REFERENCES services(service_id),
    name VARCHAR(100) NOT NULL UNIQUE,
    cost NUMERIC(12, 2) NOT NULL CHECK (cost >= 0),
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'inactive'))
);
CREATE TABLE subscriptions (
    subscription_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    tariff_plan_id INTEGER NOT NULL REFERENCES tariff_plans(tariff_plan_id),
    started_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMPTZ,
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'paused', 'ended')),
    CHECK (ended_at IS NULL OR ended_at >= started_at)
);
CREATE TABLE invoices (
    invoice_id INTEGER PRIMARY KEY,
    subscription_id INTEGER NOT NULL REFERENCES subscriptions(subscription_id),
    amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
    issued_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    due_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('pending', 'paid', 'overdue', 'cancelled')),
    CHECK (due_date >= issued_at::date)
);
CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    invoice_id INTEGER NOT NULL REFERENCES invoices(invoice_id),
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    payment_type VARCHAR(20) NOT NULL CHECK (payment_type IN ('card', 'bank_transfer', 'cash')),
    status VARCHAR(20) NOT NULL CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
    paid_at TIMESTAMPTZ
);
CREATE TABLE equipment_models (
    equipment_model_id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    equipment_type VARCHAR(50) NOT NULL,
    cost NUMERIC(12, 2) NOT NULL CHECK (cost >= 0),
    UNIQUE (name, equipment_type)
);
CREATE TABLE equipment (
    equipment_id INTEGER PRIMARY KEY,
    equipment_model_id INTEGER NOT NULL REFERENCES equipment_models(equipment_model_id),
    serial_number VARCHAR(100) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL CHECK (status IN ('available', 'assigned', 'repair', 'retired'))
);
CREATE TABLE equipment_assignments (
    equipment_assignment_id INTEGER PRIMARY KEY,
    equipment_id INTEGER NOT NULL REFERENCES equipment(equipment_id),
    subscription_id INTEGER NOT NULL REFERENCES subscriptions(subscription_id),
    started_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMPTZ,
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'returned', 'lost')),
    CHECK (ended_at IS NULL OR ended_at >= started_at)
);
CREATE TABLE support_tickets (
    support_ticket_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    employee_id INTEGER REFERENCES employees(employee_id),
    description TEXT NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('open', 'in_progress', 'solved', 'closed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    solved_at TIMESTAMPTZ,
    CHECK (solved_at IS NULL OR solved_at >= created_at)
);
INSERT INTO departments (department_id, name, phone, location) VALUES
    (1, 'Customer Support', '+7 727 111 11 11', 'Almaty'),
    (2, 'Technical Department', '+7 717 222 22 22', 'Astana'),
    (3, 'Sales Department', '+7 727 333 33 33', 'Almaty');
INSERT INTO employees (employee_id, department_id, name, surname, email, phone) VALUES
    (1, 1, 'Yeldos', 'Abildos', 'yeldos.abildos84@example.com', '+7 701 483 27 16'),
    (2, 2, 'Alfiya', 'Sugiralieva', 'alfiya.sugiralieva27@example.com', '+7 702 915 48 03'),
    (3, 3, 'Alibi', 'Kamidolla', 'alibi.kamidolla61@example.com', '+7 707 326 51 84');
INSERT INTO customers (customer_id, name, surname, email, phone, status) VALUES
    (1, 'Gani', 'Karimov', 'gani.karimov53@example.com', '+7 705 842 19 37', 'active'),
    (2, 'Abdirahman', 'Kylyshbai', 'abdirahman.kylyshbai92@example.com', '+7 747 613 90 52', 'active'),
    (3, 'Alisher', 'Muratbekov', 'alisher.muratbekov38@example.com', '+7 701 957 36 28', 'active'),
    (4, 'Alisher', 'Panabaev', 'alisher.panabaev75@example.com', '+7 708 204 75 61', 'active'),
    (5, 'Timur', 'Murat', 'timur.murat19@example.com', '+7 771 584 23 09', 'active'),
    (6, 'Altynai', 'Torehanova', 'altynai.torehanova46@example.com', '+7 777 639 10 45', 'inactive'),
    (7, 'Nurzhigit', 'Kupagulov', 'nurzhigit.kupagulov72@example.com', '+7 775 418 72 35', 'active'),
    (8, 'Amirbek', 'Khakimzhan', 'amirbek.khakimzhan04@example.com', '+7 700 956 04 81', 'active'),
    (9, 'Aiya', 'Zaurbayeva', 'aiya.zaurbayeva39@example.com', '+7 701 275 39 64', 'active'),
    (10, 'Aiya', 'Makhmetova', 'aiya.makhmetova67@example.com', '+7 702 831 67 20', 'active'),
    (11, 'Argyn', 'Zhakulin', 'argyn.zhakulin14@example.com', '+7 707 593 14 82', 'active'),
    (12, 'Miras', 'Auezov', 'miras.auezov98@example.com', '+7 705 260 98 47', 'inactive'),
    (13, 'Aidyn', 'Alpysbai', 'aidyn.alpysbai06@example.com', '+7 747 924 06 13', 'active'),
    (14, 'Alisher', 'Salimgerei', 'alisher.salimgerei41@example.com', '+7 708 416 53 90', 'active'),
    (15, 'Daulet', 'Abildin', 'daulet.abildin86@example.com', '+7 771 309 86 24', 'active'),
    (16, 'Ramazan', 'Abildos', 'ramazan.abildos52@example.com', '+7 777 852 41 06', 'active'),
    (17, 'Yerbol', 'Abildos', 'yerbol.abildos20@example.com', '+7 775 638 20 71', 'active'),
    (18, 'Aidos', 'Abilkaiyr', 'aidos.abilkaiyr57@example.com', '+7 700 194 57 38', 'inactive');
INSERT INTO services (service_id, name, availability) VALUES
    (1, 'Home Internet (Kazakhtelecom)', TRUE),
    (2, 'Mobile Communication (ALTEL)', TRUE),
    (3, 'TV+ Kazakhtelecom', TRUE);
INSERT INTO tariff_plans (tariff_plan_id, service_id, name, cost, status) VALUES
    (1, 1, 'Internet 200 (Kazakhtelecom)', 7999.00, 'active'),
    (2, 2, 'Erkin+ (ALTEL)', 5490.00, 'active'),
    (3, 3, 'TV+ 30 days (Kcell/Activ)', 3990.00, 'active');
INSERT INTO subscriptions (subscription_id, customer_id, tariff_plan_id, started_at, ended_at, status) VALUES
    (1, 1, 1, '2026-08-01 10:00:00+05', NULL, 'active'),
    (2, 2, 2, '2026-08-15 12:30:00+05', NULL, 'active'),
    (3, 3, 3, '2025-10-01 09:00:00+05', '2026-03-01 09:00:00+05', 'ended');
INSERT INTO invoices (invoice_id, subscription_id, amount, issued_at, due_date, status) VALUES
    (1, 1, 7999.00, '2026-10-01 08:00:00+05', '2026-10-15', 'paid'),
    (2, 2, 5490.00, '2026-10-02 08:05:00+05', '2026-10-16', 'overdue'),
    (3, 3, 3990.00, '2026-02-01 08:00:00+05', '2026-02-15', 'paid');
INSERT INTO payments (payment_id, invoice_id, amount, payment_type, status, paid_at) VALUES
    (1, 1, 7999.00, 'card', 'completed', '2026-10-03 14:20:00+05'),
    (2, 2, 5490.00, 'bank_transfer', 'pending', NULL),
    (3, 3, 3990.00, 'cash', 'completed', '2026-02-10 11:00:00+05');
INSERT INTO equipment_models (equipment_model_id, name, description, equipment_type, cost) VALUES
    (1, 'Ericsson T073G', 'Kazakhtelecom Wi-Fi router; rental 400 KZT per month', 'router', 400.00),
    (2, 'Wi-Fi LTE Router', 'Kazakhtelecom wireless router; rental 450 KZT per month', 'router', 450.00),
    (3, 'Eltex NV100', 'Kazakhtelecom IPTV set-top box; rental 500 KZT per month', 'tv_receiver', 500.00);
INSERT INTO equipment (equipment_id, equipment_model_id, serial_number, status) VALUES
    (1, 1, 'KT-DEV-000001', 'assigned'),
    (2, 2, 'KT-DEV-000002', 'available'),
    (3, 3, 'KT-DEV-000003', 'available');
INSERT INTO equipment_assignments
    (equipment_assignment_id, equipment_id, subscription_id, started_at, ended_at, status) VALUES
    (1, 1, 1, '2026-08-01 10:30:00+05', NULL, 'active'),
    (2, 3, 3, '2025-10-01 10:00:00+05', '2026-03-01 10:00:00+05', 'returned'),
    (3, 2, 2, '2026-08-15 13:00:00+05', '2026-09-01 10:00:00+05', 'returned');
INSERT INTO support_tickets
    (support_ticket_id, customer_id, employee_id, description, status, created_at, solved_at) VALUES
    (1, 1, 1, 'Internet connection is unstable in the evening.', 'solved',
     '2026-09-20 18:00:00+05', '2026-09-21 11:30:00+05'),
    (2, 2, 2, 'Mobile data is unavailable after changing the tariff.', 'in_progress',
     '2026-10-08 09:15:00+05', NULL),
    (3, 3, NULL, 'Request for a copy of the final invoice.', 'open',
     '2026-03-02 15:40:00+05', NULL);
CREATE ROLE support_staff NOLOGIN;
CREATE ROLE billing_staff NOLOGIN;
GRANT SELECT ON customers, subscriptions, tariff_plans, services,
    invoices, payments, equipment_models, equipment,
    equipment_assignments, departments, employees
    TO support_staff;
GRANT SELECT, INSERT, UPDATE, DELETE ON support_tickets TO support_staff;
GRANT SELECT ON customers, subscriptions, tariff_plans, services
    TO billing_staff;
GRANT SELECT, INSERT, UPDATE, DELETE ON invoices, payments TO billing_staff;

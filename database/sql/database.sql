-- Telecommunications company database

CREATE TABLE departments (
    department_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    location VARCHAR(255)
);

CREATE TABLE employees (
    employee_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    department_id INTEGER NOT NULL REFERENCES departments(department_id),
    name VARCHAR(100) NOT NULL,
    surname VARCHAR(100) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    phone VARCHAR(20)
);

CREATE TABLE customers (
    customer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    surname VARCHAR(100) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'inactive', 'blocked'))
);

CREATE TABLE services (
    service_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    availability BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE tariff_plans (
    tariff_plan_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_id INTEGER NOT NULL REFERENCES services(service_id),
    name VARCHAR(100) NOT NULL UNIQUE,
    cost NUMERIC(12, 2) NOT NULL CHECK (cost >= 0),
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'inactive'))
);

CREATE TABLE subscriptions (
    subscription_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    tariff_plan_id INTEGER NOT NULL REFERENCES tariff_plans(tariff_plan_id),
    started_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMPTZ,
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'paused', 'ended')),
    CHECK (ended_at IS NULL OR ended_at >= started_at)
);

CREATE TABLE invoices (
    invoice_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    subscription_id INTEGER NOT NULL REFERENCES subscriptions(subscription_id),
    amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
    issued_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    due_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('pending', 'paid', 'overdue', 'cancelled')),
    CHECK (due_date >= issued_at::date)
);

CREATE TABLE payments (
    payment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    invoice_id INTEGER NOT NULL REFERENCES invoices(invoice_id),
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    payment_type VARCHAR(20) NOT NULL CHECK (payment_type IN ('card', 'bank_transfer', 'cash')),
    status VARCHAR(20) NOT NULL CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
    paid_at TIMESTAMPTZ
);

CREATE TABLE equipment_models (
    equipment_model_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    equipment_type VARCHAR(50) NOT NULL,
    cost NUMERIC(12, 2) NOT NULL CHECK (cost >= 0),
    UNIQUE (name, equipment_type)
);

CREATE TABLE equipment (
    equipment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    equipment_model_id INTEGER NOT NULL REFERENCES equipment_models(equipment_model_id),
    serial_number VARCHAR(100) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL CHECK (status IN ('available', 'assigned', 'repair', 'retired'))
);

CREATE TABLE equipment_assignments (
    equipment_assignment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    equipment_id INTEGER NOT NULL REFERENCES equipment(equipment_id),
    subscription_id INTEGER NOT NULL REFERENCES subscriptions(subscription_id),
    started_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMPTZ,
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'returned', 'lost')),
    CHECK (ended_at IS NULL OR ended_at >= started_at)
);

CREATE TABLE support_tickets (
    support_ticket_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    employee_id INTEGER REFERENCES employees(employee_id),
    description TEXT NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('open', 'in_progress', 'solved', 'closed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    solved_at TIMESTAMPTZ,
    CHECK (solved_at IS NULL OR solved_at >= created_at)
);

INSERT INTO departments (name, phone, location) VALUES
    ('Customer Support', '+7 727 111 11 11', 'Almaty'),
    ('Technical Department', '+7 717 222 22 22', 'Astana'),
    ('Sales Department', '+7 727 333 33 33', 'Almaty');

INSERT INTO employees (department_id, name, surname, email, phone) VALUES
    (1, 'Aruzhan', 'Sarsenova', 'aruzhan.sarsenova@telecom.kz', '+7 701 111 10 01'),
    (2, 'Dias', 'Nurgaliyev', 'dias.nurgaliyev@telecom.kz', '+7 702 222 20 02'),
    (3, 'Madi', 'Akhmetov', 'madi.akhmetov@telecom.kz', '+7 705 333 30 03');

INSERT INTO customers (name, surname, email, phone, status) VALUES
    ('Aliya', 'Bekova', 'aliya.bekova@example.com', '+7 777 100 00 01', 'active'),
    ('Timur', 'Omarov', 'timur.omarov@example.com', '+7 777 100 00 02', 'active'),
    ('Dana', 'Iskakova', 'dana.iskakova@example.com', '+7 777 100 00 03', 'inactive');

INSERT INTO services (name, availability) VALUES
    ('Home Internet', TRUE),
    ('Mobile Communication', TRUE),
    ('Digital Television', TRUE);

INSERT INTO tariff_plans (service_id, name, cost, status) VALUES
    (1, 'Internet 100', 6990.00, 'active'),
    (2, 'Mobile Plus', 4990.00, 'active'),
    (3, 'TV Family', 3990.00, 'active');

INSERT INTO subscriptions (customer_id, tariff_plan_id, started_at, ended_at, status) VALUES
    (1, 1, '2026-01-10 10:00:00+05', NULL, 'active'),
    (2, 2, '2026-02-15 12:30:00+05', NULL, 'active'),
    (3, 3, '2025-09-01 09:00:00+05', '2026-06-01 09:00:00+05', 'ended');

INSERT INTO invoices (subscription_id, amount, issued_at, due_date, status) VALUES
    (1, 6990.00, '2026-09-01 08:00:00+05', '2026-09-15', 'paid'),
    (2, 4990.00, '2026-09-01 08:05:00+05', '2026-09-15', 'pending'),
    (3, 3990.00, '2026-05-01 08:00:00+05', '2026-05-15', 'paid');

INSERT INTO payments (invoice_id, amount, payment_type, status, paid_at) VALUES
    (1, 6990.00, 'card', 'completed', '2026-09-03 14:20:00+05'),
    (2, 4990.00, 'bank_transfer', 'pending', NULL),
    (3, 3990.00, 'cash', 'completed', '2026-05-10 11:00:00+05');

INSERT INTO equipment_models (name, description, equipment_type, cost) VALUES
    ('Huawei HG8245H', 'Optical network terminal with Wi-Fi', 'router', 25000.00),
    ('TP-Link Archer C6', 'Dual-band wireless router', 'router', 18000.00),
    ('SML-482 Base', 'Digital television receiver', 'tv_receiver', 22000.00);

INSERT INTO equipment (equipment_model_id, serial_number, status) VALUES
    (1, 'HW-ONT-000001', 'assigned'),
    (2, 'TPL-C6-000002', 'available'),
    (3, 'SML-TV-000003', 'assigned');

INSERT INTO equipment_assignments
    (equipment_id, subscription_id, started_at, ended_at, status) VALUES
    (1, 1, '2026-01-10 10:30:00+05', NULL, 'active'),
    (3, 3, '2025-09-01 10:00:00+05', '2026-06-01 10:00:00+05', 'returned'),
    (2, 2, '2026-02-15 13:00:00+05', '2026-03-01 10:00:00+05', 'returned');

INSERT INTO support_tickets
    (customer_id, employee_id, description, status, created_at, solved_at) VALUES
    (1, 1, 'Internet connection is unstable in the evening.', 'solved',
     '2026-08-20 18:00:00+05', '2026-08-21 11:30:00+05'),
    (2, 2, 'Mobile data is unavailable after changing the tariff.', 'in_progress',
     '2026-09-08 09:15:00+05', NULL),
    (3, NULL, 'Request for a copy of the final invoice.', 'open',
     '2026-09-09 15:40:00+05', NULL);

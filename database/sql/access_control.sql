-- Group roles do not log in directly. Individual user accounts can be added
-- to one of these roles by the database administrator.
CREATE ROLE support_staff NOLOGIN;
CREATE ROLE billing_staff NOLOGIN;

-- Customer support employees may work with support requests. They can read
-- related customer, subscription, service, billing, equipment and staff data.
GRANT SELECT ON customers, subscriptions, tariff_plans, services,
    invoices, payments, equipment_models, equipment,
    equipment_assignments, departments, employees
    TO support_staff;
GRANT SELECT, INSERT, UPDATE, DELETE ON support_tickets TO support_staff;
GRANT USAGE, SELECT ON SEQUENCE support_tickets_support_ticket_id_seq
    TO support_staff;

-- Billing employees may manage invoices and payments. They can read only the
-- customer and subscription information needed for billing.
GRANT SELECT ON customers, subscriptions, tariff_plans, services
    TO billing_staff;
GRANT SELECT, INSERT, UPDATE, DELETE ON invoices, payments TO billing_staff;
GRANT USAGE, SELECT ON SEQUENCE invoices_invoice_id_seq,
    payments_payment_id_seq TO billing_staff;

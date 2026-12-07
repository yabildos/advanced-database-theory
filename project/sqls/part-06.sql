
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM support_ops_group;
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM billing_ops_group;

GRANT SELECT ON customers, subscriptions, tariff_plans, services,
    invoices, payments, equipment_models, equipment,
    equipment_assignments, departments, employees
    TO support_ops_group;
GRANT SELECT, INSERT, UPDATE, DELETE ON support_tickets TO support_ops_group;

GRANT SELECT ON customers, subscriptions, tariff_plans, services
    TO billing_ops_group;
GRANT SELECT, INSERT, UPDATE, DELETE ON invoices, payments TO billing_ops_group;

BEGIN;
SET ROLE support_ops_group;
SELECT current_user AS active_role;
INSERT INTO support_tickets
    (support_ticket_id, customer_id, description, status)
VALUES
    (900006, 1, 'Support write privilege check', 'open')
RETURNING support_ticket_id, description, status;
UPDATE support_tickets
SET status = 'closed'
WHERE support_ticket_id = 900006
RETURNING support_ticket_id, status;
DELETE FROM support_tickets
WHERE support_ticket_id = 900006
RETURNING support_ticket_id;
RESET ROLE;
ROLLBACK;

BEGIN;
SET ROLE billing_ops_group;
SELECT current_user AS active_role;
INSERT INTO invoices
    (invoice_id, subscription_id, amount, issued_at, due_date, status)
VALUES
    (900006, 1, 1.00, CURRENT_TIMESTAMP, CURRENT_DATE + 14, 'pending')
RETURNING invoice_id, amount, status;
UPDATE invoices
SET amount = 2.00
WHERE invoice_id = 900006
RETURNING invoice_id, amount;
DELETE FROM invoices
WHERE invoice_id = 900006
RETURNING invoice_id;
RESET ROLE;
ROLLBACK;

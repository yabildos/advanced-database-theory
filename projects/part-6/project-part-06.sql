-- Part 6: table privileges and SET ROLE checks.
-- Run as the database owner/administrator in the same database as Part 0.
-- Group roles are created in Part 5.

-- Reset prior table privileges for these groups so this script is repeatable.
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM support_ops_group;
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM billing_ops_group;

-- Support staff can read the operational/account tables and manage tickets.
GRANT SELECT ON customers, subscriptions, tariff_plans, services,
    invoices, payments, equipment_models, equipment,
    equipment_assignments, departments, employees
    TO support_ops_group;
GRANT SELECT, INSERT, UPDATE, DELETE ON support_tickets TO support_ops_group;

-- Billing staff can read customer/subscription/tariff data and manage billing.
GRANT SELECT ON customers, subscriptions, tariff_plans, services
    TO billing_ops_group;
GRANT SELECT, INSERT, UPDATE, DELETE ON invoices, payments TO billing_ops_group;

-- Check support permissions as a member of the support group.
SET ROLE support_ops_group;
SELECT current_user AS active_role;
SELECT support_ticket_id, status FROM support_tickets ORDER BY support_ticket_id;
RESET ROLE;

-- Check billing permissions as a member of the billing group.
SET ROLE billing_ops_group;
SELECT current_user AS active_role;
SELECT invoice_id, amount, status FROM invoices ORDER BY invoice_id;
RESET ROLE;

-- Optional negative checks: run each statement separately and capture the
-- expected permission error in psql. Do not execute them as the database owner.
-- SET ROLE support_ops_group;
-- INSERT INTO invoices (invoice_id, subscription_id, amount, issued_at, due_date, status)
-- VALUES (999, 1, 1.00, CURRENT_TIMESTAMP, CURRENT_DATE, 'pending');
-- RESET ROLE;
-- SET ROLE billing_ops_group;
-- INSERT INTO support_tickets (support_ticket_id, customer_id, description, status)
-- VALUES (999, 1, 'Permission check', 'open');
-- RESET ROLE;

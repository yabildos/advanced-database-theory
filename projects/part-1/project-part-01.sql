-- Part 1: query results exported to CSV with psql \copy.
-- Run from the projects directory: \i part-1/project-part-01.sql
-- Open the resulting files in Excel or LibreOffice Calc and capture screenshots.

-- 1. Active/paused customer subscriptions with tariff prices.
\copy (SELECT c.customer_id, c.name, c.surname, s.subscription_id, sv.name AS service, tp.name AS tariff, tp.cost AS monthly_cost_kzt, s.started_at, s.status FROM customers AS c JOIN subscriptions AS s ON s.customer_id = c.customer_id JOIN tariff_plans AS tp ON tp.tariff_plan_id = s.tariff_plan_id JOIN services AS sv ON sv.service_id = tp.service_id WHERE s.status IN ('active', 'paused') AND tp.cost BETWEEN 3000 AND 10000 ORDER BY c.surname, c.name) TO 'part-1/active-subscriptions.csv' WITH (FORMAT CSV, HEADER);

-- 2. October 2026 invoice and payment status report.
\copy (SELECT i.invoice_id, c.surname || ' ' || c.name AS customer, i.amount AS invoice_amount_kzt, i.issued_at::date AS issued_date, i.due_date, i.status AS invoice_status, p.status AS payment_status, p.payment_type FROM invoices AS i JOIN subscriptions AS s ON s.subscription_id = i.subscription_id JOIN customers AS c ON c.customer_id = s.customer_id LEFT JOIN payments AS p ON p.invoice_id = i.invoice_id WHERE i.issued_at >= TIMESTAMPTZ '2026-10-01 00:00:00+05' AND i.issued_at < TIMESTAMPTZ '2026-11-01 00:00:00+05' AND i.status IN ('paid', 'overdue', 'pending') ORDER BY i.due_date, customer) TO 'part-1/october-invoices.csv' WITH (FORMAT CSV, HEADER);

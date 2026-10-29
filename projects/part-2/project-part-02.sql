-- Part 2: export relational data as JSON documents with psql \copy.
-- Run from the projects directory: \i part-2/project-part-02.sql
-- Open the JSON files in a text editor and capture screenshots for the report.

-- 1. Customer subscriptions as an ordered JSON array.
\copy (SELECT COALESCE(jsonb_agg(jsonb_build_object('customer_id', c.customer_id, 'customer', c.surname || ' ' || c.name, 'subscription_id', s.subscription_id, 'service', sv.name, 'tariff', tp.name, 'monthly_cost_kzt', tp.cost, 'started_at', s.started_at, 'status', s.status) ORDER BY c.customer_id), '[]'::jsonb)::text AS subscriptions_json FROM customers AS c JOIN subscriptions AS s ON s.customer_id = c.customer_id JOIN tariff_plans AS tp ON tp.tariff_plan_id = s.tariff_plan_id JOIN services AS sv ON sv.service_id = tp.service_id) TO 'part-2/customer-subscriptions.json' WITH (FORMAT TEXT);

-- 2. Invoices and their payment details as an ordered JSON array.
\copy (SELECT COALESCE(jsonb_agg(jsonb_build_object('invoice_id', i.invoice_id, 'customer', c.surname || ' ' || c.name, 'amount_kzt', i.amount, 'issued_at', i.issued_at, 'due_date', i.due_date, 'invoice_status', i.status, 'payment', CASE WHEN p.payment_id IS NULL THEN NULL ELSE jsonb_build_object('payment_id', p.payment_id, 'amount_kzt', p.amount, 'type', p.payment_type, 'status', p.status, 'paid_at', p.paid_at) END) ORDER BY i.invoice_id), '[]'::jsonb)::text AS invoices_json FROM invoices AS i JOIN subscriptions AS s ON s.subscription_id = i.subscription_id JOIN customers AS c ON c.customer_id = s.customer_id LEFT JOIN payments AS p ON p.invoice_id = i.invoice_id) TO 'part-2/invoices-with-payments.json' WITH (FORMAT TEXT);

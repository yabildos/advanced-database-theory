-- For each query: result, plan before index, index, plan after index.

-- Query 1 (from Part 1): active subscriptions in a price range.
SELECT s.subscription_id, s.status, tp.name, tp.cost
FROM subscriptions AS s
JOIN tariff_plans AS tp ON tp.tariff_plan_id = s.tariff_plan_id
WHERE s.status = 'active' AND tp.cost BETWEEN 3000 AND 10000
ORDER BY tp.cost;
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.subscription_id, s.status, tp.name, tp.cost
FROM subscriptions AS s
JOIN tariff_plans AS tp ON tp.tariff_plan_id = s.tariff_plan_id
WHERE s.status = 'active' AND tp.cost BETWEEN 3000 AND 10000
ORDER BY tp.cost;
CREATE INDEX idx_subscriptions_status_tariff
    ON subscriptions (status, tariff_plan_id);
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.subscription_id, s.status, tp.name, tp.cost
FROM subscriptions AS s
JOIN tariff_plans AS tp ON tp.tariff_plan_id = s.tariff_plan_id
WHERE s.status = 'active' AND tp.cost BETWEEN 3000 AND 10000
ORDER BY tp.cost;

-- Query 2 (from Part 1): invoices issued in October 2026.
SELECT invoice_id, issued_at, due_date, status, amount
FROM invoices
WHERE issued_at >= TIMESTAMPTZ '2026-10-01 00:00:00+05'
  AND issued_at <  TIMESTAMPTZ '2026-11-01 00:00:00+05'
ORDER BY issued_at;
EXPLAIN (ANALYZE, BUFFERS)
SELECT invoice_id, issued_at, due_date, status, amount FROM invoices
WHERE issued_at >= TIMESTAMPTZ '2026-10-01 00:00:00+05'
  AND issued_at < TIMESTAMPTZ '2026-11-01 00:00:00+05' ORDER BY issued_at;
CREATE INDEX idx_invoices_issued_at ON invoices (issued_at);
EXPLAIN (ANALYZE, BUFFERS)
SELECT invoice_id, issued_at, due_date, status, amount FROM invoices
WHERE issued_at >= TIMESTAMPTZ '2026-10-01 00:00:00+05'
  AND issued_at < TIMESTAMPTZ '2026-11-01 00:00:00+05' ORDER BY issued_at;

-- Query 3 (from Part 3): payments and running total per invoice.
SELECT invoice_id, payment_id, amount, paid_at,
       SUM(amount) OVER (PARTITION BY invoice_id
                         ORDER BY paid_at NULLS LAST, payment_id) AS running_total
FROM payments ORDER BY invoice_id, paid_at NULLS LAST, payment_id;
EXPLAIN (ANALYZE, BUFFERS)
SELECT invoice_id, payment_id, amount, paid_at,
       SUM(amount) OVER (PARTITION BY invoice_id
                         ORDER BY paid_at NULLS LAST, payment_id) AS running_total
FROM payments ORDER BY invoice_id, paid_at NULLS LAST, payment_id;
CREATE INDEX idx_payments_invoice_paid
    ON payments (invoice_id, paid_at, payment_id);
EXPLAIN (ANALYZE, BUFFERS)
SELECT invoice_id, payment_id, amount, paid_at,
       SUM(amount) OVER (PARTITION BY invoice_id
                         ORDER BY paid_at NULLS LAST, payment_id) AS running_total
FROM payments ORDER BY invoice_id, paid_at NULLS LAST, payment_id;

-- Query 4 (from Part 3): employee ticket counts.
SELECT e.employee_id, e.surname, COUNT(t.support_ticket_id) AS ticket_count
FROM employees AS e
LEFT JOIN support_tickets AS t ON t.employee_id = e.employee_id
GROUP BY e.employee_id, e.surname ORDER BY ticket_count DESC;
EXPLAIN (ANALYZE, BUFFERS)
SELECT e.employee_id, e.surname, COUNT(t.support_ticket_id) AS ticket_count
FROM employees AS e LEFT JOIN support_tickets AS t ON t.employee_id = e.employee_id
GROUP BY e.employee_id, e.surname ORDER BY ticket_count DESC;
CREATE INDEX idx_support_tickets_employee ON support_tickets (employee_id);
EXPLAIN (ANALYZE, BUFFERS)
SELECT e.employee_id, e.surname, COUNT(t.support_ticket_id) AS ticket_count
FROM employees AS e LEFT JOIN support_tickets AS t ON t.employee_id = e.employee_id
GROUP BY e.employee_id, e.surname ORDER BY ticket_count DESC;

-- Query 5 (from Part 4): invoices by status and date.
SELECT invoice_id, status, issued_at, amount,
       FIRST_VALUE(amount) OVER (PARTITION BY status
                                 ORDER BY issued_at, invoice_id) AS first_amount
FROM invoices ORDER BY status, issued_at, invoice_id;
EXPLAIN (ANALYZE, BUFFERS)
SELECT invoice_id, status, issued_at, amount,
       FIRST_VALUE(amount) OVER (PARTITION BY status
                                 ORDER BY issued_at, invoice_id) AS first_amount
FROM invoices ORDER BY status, issued_at, invoice_id;
CREATE INDEX idx_invoices_status_issued
    ON invoices (status, issued_at, invoice_id);
EXPLAIN (ANALYZE, BUFFERS)
SELECT invoice_id, status, issued_at, amount,
       FIRST_VALUE(amount) OVER (PARTITION BY status
                                 ORDER BY issued_at, invoice_id) AS first_amount
FROM invoices ORDER BY status, issued_at, invoice_id;



DROP INDEX IF EXISTS idx_part08_subscriptions_status_tariff;
SELECT c.customer_id, c.name, c.surname, s.subscription_id,
       sv.name AS service, tp.name AS tariff, tp.cost AS monthly_cost_kzt,
       s.started_at, s.status
FROM customers AS c
JOIN subscriptions AS s ON s.customer_id = c.customer_id
JOIN tariff_plans AS tp ON tp.tariff_plan_id = s.tariff_plan_id
JOIN services AS sv ON sv.service_id = tp.service_id
WHERE s.status IN ('active', 'paused') AND tp.cost BETWEEN 3000 AND 10000
ORDER BY c.surname, c.name;
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.customer_id, c.name, c.surname, s.subscription_id,
       sv.name AS service, tp.name AS tariff, tp.cost AS monthly_cost_kzt,
       s.started_at, s.status
FROM customers AS c
JOIN subscriptions AS s ON s.customer_id = c.customer_id
JOIN tariff_plans AS tp ON tp.tariff_plan_id = s.tariff_plan_id
JOIN services AS sv ON sv.service_id = tp.service_id
WHERE s.status IN ('active', 'paused') AND tp.cost BETWEEN 3000 AND 10000
ORDER BY c.surname, c.name;
CREATE INDEX idx_part08_subscriptions_status_tariff
    ON subscriptions (status, tariff_plan_id, customer_id);
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.customer_id, c.name, c.surname, s.subscription_id,
       sv.name AS service, tp.name AS tariff, tp.cost AS monthly_cost_kzt,
       s.started_at, s.status
FROM customers AS c
JOIN subscriptions AS s ON s.customer_id = c.customer_id
JOIN tariff_plans AS tp ON tp.tariff_plan_id = s.tariff_plan_id
JOIN services AS sv ON sv.service_id = tp.service_id
WHERE s.status IN ('active', 'paused') AND tp.cost BETWEEN 3000 AND 10000
ORDER BY c.surname, c.name;

DROP INDEX IF EXISTS idx_part08_invoices_issued_status;
SELECT i.invoice_id, c.surname || ' ' || c.name AS customer,
       i.amount AS invoice_amount_kzt, i.issued_at::date AS issued_date,
       i.due_date, i.status AS invoice_status, p.status AS payment_status,
       p.payment_type
FROM invoices AS i
JOIN subscriptions AS s ON s.subscription_id = i.subscription_id
JOIN customers AS c ON c.customer_id = s.customer_id
LEFT JOIN payments AS p ON p.invoice_id = i.invoice_id
WHERE i.issued_at >= TIMESTAMPTZ '2026-10-01 00:00:00+05'
  AND i.issued_at < TIMESTAMPTZ '2026-11-01 00:00:00+05'
  AND i.status IN ('paid', 'overdue', 'pending')
ORDER BY i.due_date, customer;
EXPLAIN (ANALYZE, BUFFERS)
SELECT i.invoice_id, c.surname || ' ' || c.name AS customer,
       i.amount AS invoice_amount_kzt, i.issued_at::date AS issued_date,
       i.due_date, i.status AS invoice_status, p.status AS payment_status,
       p.payment_type
FROM invoices AS i
JOIN subscriptions AS s ON s.subscription_id = i.subscription_id
JOIN customers AS c ON c.customer_id = s.customer_id
LEFT JOIN payments AS p ON p.invoice_id = i.invoice_id
WHERE i.issued_at >= TIMESTAMPTZ '2026-10-01 00:00:00+05'
  AND i.issued_at < TIMESTAMPTZ '2026-11-01 00:00:00+05'
  AND i.status IN ('paid', 'overdue', 'pending')
ORDER BY i.due_date, customer;
CREATE INDEX idx_part08_invoices_issued_status
    ON invoices (issued_at, status, due_date);
EXPLAIN (ANALYZE, BUFFERS)
SELECT i.invoice_id, c.surname || ' ' || c.name AS customer,
       i.amount AS invoice_amount_kzt, i.issued_at::date AS issued_date,
       i.due_date, i.status AS invoice_status, p.status AS payment_status,
       p.payment_type
FROM invoices AS i
JOIN subscriptions AS s ON s.subscription_id = i.subscription_id
JOIN customers AS c ON c.customer_id = s.customer_id
LEFT JOIN payments AS p ON p.invoice_id = i.invoice_id
WHERE i.issued_at >= TIMESTAMPTZ '2026-10-01 00:00:00+05'
  AND i.issued_at < TIMESTAMPTZ '2026-11-01 00:00:00+05'
  AND i.status IN ('paid', 'overdue', 'pending')
ORDER BY i.due_date, customer;

DROP INDEX IF EXISTS idx_part08_payments_invoice_paid;
SELECT invoice_id, payment_id, amount, status, paid_at,
       SUM(amount) OVER (PARTITION BY invoice_id
                         ORDER BY paid_at NULLS LAST, payment_id
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
           AS running_payment_total
FROM payments
ORDER BY invoice_id, paid_at NULLS LAST, payment_id;
EXPLAIN (ANALYZE, BUFFERS)
SELECT invoice_id, payment_id, amount, status, paid_at,
       SUM(amount) OVER (PARTITION BY invoice_id
                         ORDER BY paid_at NULLS LAST, payment_id
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
           AS running_payment_total
FROM payments
ORDER BY invoice_id, paid_at NULLS LAST, payment_id;
CREATE INDEX idx_part08_payments_invoice_paid
    ON payments (invoice_id, paid_at, payment_id);
EXPLAIN (ANALYZE, BUFFERS)
SELECT invoice_id, payment_id, amount, status, paid_at,
       SUM(amount) OVER (PARTITION BY invoice_id
                         ORDER BY paid_at NULLS LAST, payment_id
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
           AS running_payment_total
FROM payments
ORDER BY invoice_id, paid_at NULLS LAST, payment_id;

DROP INDEX IF EXISTS idx_part08_tickets_employee;
SELECT employee_id, name, surname, department, ticket_count,
       DENSE_RANK() OVER (PARTITION BY department_id ORDER BY ticket_count DESC)
           AS ticket_rank_in_department
FROM (
    SELECT e.employee_id, e.name, e.surname, e.department_id,
           d.name AS department, COUNT(t.support_ticket_id) AS ticket_count
    FROM employees AS e
    JOIN departments AS d ON d.department_id = e.department_id
    LEFT JOIN support_tickets AS t ON t.employee_id = e.employee_id
    GROUP BY e.employee_id, e.name, e.surname, e.department_id, d.name
) AS employee_ticket_counts
ORDER BY department, ticket_rank_in_department, employee_id;
EXPLAIN (ANALYZE, BUFFERS)
SELECT employee_id, name, surname, department, ticket_count,
       DENSE_RANK() OVER (PARTITION BY department_id ORDER BY ticket_count DESC)
           AS ticket_rank_in_department
FROM (
    SELECT e.employee_id, e.name, e.surname, e.department_id,
           d.name AS department, COUNT(t.support_ticket_id) AS ticket_count
    FROM employees AS e
    JOIN departments AS d ON d.department_id = e.department_id
    LEFT JOIN support_tickets AS t ON t.employee_id = e.employee_id
    GROUP BY e.employee_id, e.name, e.surname, e.department_id, d.name
) AS employee_ticket_counts
ORDER BY department, ticket_rank_in_department, employee_id;
CREATE INDEX idx_part08_tickets_employee ON support_tickets (employee_id);
EXPLAIN (ANALYZE, BUFFERS)
SELECT employee_id, name, surname, department, ticket_count,
       DENSE_RANK() OVER (PARTITION BY department_id ORDER BY ticket_count DESC)
           AS ticket_rank_in_department
FROM (
    SELECT e.employee_id, e.name, e.surname, e.department_id,
           d.name AS department, COUNT(t.support_ticket_id) AS ticket_count
    FROM employees AS e
    JOIN departments AS d ON d.department_id = e.department_id
    LEFT JOIN support_tickets AS t ON t.employee_id = e.employee_id
    GROUP BY e.employee_id, e.name, e.surname, e.department_id, d.name
) AS employee_ticket_counts
ORDER BY department, ticket_rank_in_department, employee_id;

DROP INDEX IF EXISTS idx_part08_invoices_status_issued;
SELECT invoice_id, status, issued_at, amount,
       FIRST_VALUE(amount) OVER (PARTITION BY status ORDER BY issued_at, invoice_id)
           AS first_amount_for_status
FROM invoices
ORDER BY status, issued_at, invoice_id;
EXPLAIN (ANALYZE, BUFFERS)
SELECT invoice_id, status, issued_at, amount,
       FIRST_VALUE(amount) OVER (PARTITION BY status ORDER BY issued_at, invoice_id)
           AS first_amount_for_status
FROM invoices
ORDER BY status, issued_at, invoice_id;
CREATE INDEX idx_part08_invoices_status_issued
    ON invoices (status, issued_at, invoice_id);
EXPLAIN (ANALYZE, BUFFERS)
SELECT invoice_id, status, issued_at, amount,
       FIRST_VALUE(amount) OVER (PARTITION BY status ORDER BY issued_at, invoice_id)
           AS first_amount_for_status
FROM invoices
ORDER BY status, issued_at, invoice_id;

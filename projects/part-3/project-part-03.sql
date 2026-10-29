-- Part 3: window functions (OVER, PARTITION BY, ORDER BY, ranking).
-- Run each SELECT separately in the Part 0 database to capture its result.

-- 1. Show each customer's subscription beside the number of subscriptions
--    belonging to that customer.
SELECT c.customer_id, c.surname, c.name, s.subscription_id, s.status,
       COUNT(*) OVER (PARTITION BY c.customer_id) AS customer_subscription_count
FROM customers AS c
JOIN subscriptions AS s ON s.customer_id = c.customer_id
ORDER BY c.customer_id, s.subscription_id;

-- 2. Rank invoices from highest to lowest amount within each invoice status.
SELECT invoice_id, status, amount,
       RANK() OVER (PARTITION BY status ORDER BY amount DESC) AS amount_rank
FROM invoices
ORDER BY status, amount_rank, invoice_id;

-- 3. Give every tariff a sequential number by monthly price within its service.
SELECT sv.name AS service, tp.name AS tariff, tp.cost,
       ROW_NUMBER() OVER (PARTITION BY sv.service_id ORDER BY tp.cost, tp.tariff_plan_id)
           AS tariff_number_by_price
FROM tariff_plans AS tp
JOIN services AS sv ON sv.service_id = tp.service_id
ORDER BY service, tariff_number_by_price;

-- 4. Rank equipment models by rental price, with equal prices sharing a rank.
SELECT equipment_model_id, name, equipment_type, cost,
       DENSE_RANK() OVER (PARTITION BY equipment_type ORDER BY cost DESC)
           AS price_rank_in_type
FROM equipment_models
ORDER BY equipment_type, price_rank_in_type, name;

-- 5. Show each payment and the running total paid per invoice.
SELECT invoice_id, payment_id, amount, status, paid_at,
       SUM(amount) OVER (PARTITION BY invoice_id ORDER BY paid_at NULLS LAST, payment_id
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
           AS running_payment_total
FROM payments
ORDER BY invoice_id, paid_at NULLS LAST, payment_id;

-- 6. Compare each invoice amount to the average invoice amount for its status.
SELECT invoice_id, status, amount,
       ROUND(AVG(amount) OVER (PARTITION BY status), 2) AS average_for_status,
       amount - AVG(amount) OVER (PARTITION BY status) AS difference_from_average
FROM invoices
ORDER BY status, invoice_id;

-- 7. Show each employee's ticket count and rank employees within their department.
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

-- Part 4: ROWS/RANGE frames and value-based window functions.
-- Run each SELECT separately in the Part 0 database to capture its result.

-- 1. Running total of invoice amounts by issue date, one row at a time.
SELECT invoice_id, issued_at, amount,
       SUM(amount) OVER (ORDER BY issued_at, invoice_id
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
           AS running_invoice_total
FROM invoices
ORDER BY issued_at, invoice_id;

-- 2. Sum invoice amounts within a 30-day date range preceding each invoice.
SELECT invoice_id, issued_at::date AS issued_date, amount,
       SUM(amount) OVER (ORDER BY issued_at::date
                         RANGE BETWEEN INTERVAL '30 days' PRECEDING AND CURRENT ROW)
           AS total_in_previous_30_days
FROM invoices
ORDER BY issued_at, invoice_id;

-- 3. Compare each invoice with the previous invoice in date order.
SELECT invoice_id, issued_at, amount,
       LAG(amount) OVER (ORDER BY issued_at, invoice_id) AS previous_invoice_amount,
       amount - LAG(amount) OVER (ORDER BY issued_at, invoice_id) AS amount_change
FROM invoices
ORDER BY issued_at, invoice_id;

-- 4. Show the next payment amount for each invoice.
SELECT invoice_id, payment_id, amount, status,
       LEAD(amount) OVER (ORDER BY invoice_id, payment_id) AS next_payment_amount
FROM payments
ORDER BY invoice_id, payment_id;

-- 5. Show the first invoice amount within each invoice status.
SELECT invoice_id, status, issued_at, amount,
       FIRST_VALUE(amount) OVER (PARTITION BY status ORDER BY issued_at, invoice_id)
           AS first_amount_for_status
FROM invoices
ORDER BY status, issued_at, invoice_id;

-- 6. Show the last invoice amount within each status using an explicit full frame.
SELECT invoice_id, status, issued_at, amount,
       LAST_VALUE(amount) OVER (PARTITION BY status ORDER BY issued_at, invoice_id
                                ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
           AS last_amount_for_status
FROM invoices
ORDER BY status, issued_at, invoice_id;

-- 7. Show the second invoice amount within each status, where available.
SELECT invoice_id, status, issued_at, amount,
       NTH_VALUE(amount, 2) OVER (PARTITION BY status ORDER BY issued_at, invoice_id
                                  ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
           AS second_amount_for_status
FROM invoices
ORDER BY status, issued_at, invoice_id;

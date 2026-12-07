
SELECT invoice_id, issued_at, amount,
       SUM(amount) OVER (ORDER BY issued_at, invoice_id
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
           AS running_invoice_total
FROM invoices
ORDER BY issued_at, invoice_id;

SELECT invoice_id, issued_at::date AS issued_date, amount,
       SUM(amount) OVER (ORDER BY issued_at::date
                         RANGE BETWEEN INTERVAL '30 days' PRECEDING AND CURRENT ROW)
           AS total_in_previous_30_days
FROM invoices
ORDER BY issued_at, invoice_id;

SELECT invoice_id, issued_at, amount,
       LAG(amount) OVER (ORDER BY issued_at, invoice_id) AS previous_invoice_amount,
       amount - LAG(amount) OVER (ORDER BY issued_at, invoice_id) AS amount_change
FROM invoices
ORDER BY issued_at, invoice_id;

SELECT invoice_id, payment_id, amount, status,
       LEAD(amount) OVER (ORDER BY invoice_id, payment_id) AS next_payment_amount
FROM payments
ORDER BY invoice_id, payment_id;

SELECT invoice_id, status, issued_at, amount,
       FIRST_VALUE(amount) OVER (PARTITION BY status ORDER BY issued_at, invoice_id)
           AS first_amount_for_status
FROM invoices
ORDER BY status, issued_at, invoice_id;

SELECT invoice_id, status, issued_at, amount,
       LAST_VALUE(amount) OVER (PARTITION BY status ORDER BY issued_at, invoice_id
                                ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
           AS last_amount_for_status
FROM invoices
ORDER BY status, issued_at, invoice_id;

SELECT invoice_id, status, issued_at, amount,
       NTH_VALUE(amount, 2) OVER (PARTITION BY status ORDER BY issued_at, invoice_id
                                  ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
           AS second_amount_for_status
FROM invoices
ORDER BY status, issued_at, invoice_id;

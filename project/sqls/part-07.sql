
BEGIN;

SELECT invoice_id, amount, status
FROM invoices
WHERE invoice_id = 2
FOR UPDATE;

INSERT INTO payments
    (payment_id, invoice_id, amount, payment_type, status, paid_at)
VALUES
    (4, 2, 5490.00, 'card', 'completed', CURRENT_TIMESTAMP)
ON CONFLICT (payment_id) DO UPDATE
SET invoice_id = EXCLUDED.invoice_id,
    amount = EXCLUDED.amount,
    payment_type = EXCLUDED.payment_type,
    status = EXCLUDED.status;

UPDATE invoices
SET status = 'paid'
WHERE invoice_id = 2;

COMMIT;

SELECT i.invoice_id, i.amount AS invoice_amount, i.status AS invoice_status,
       p.payment_id, p.amount AS payment_amount, p.status AS payment_status,
       p.paid_at
FROM invoices AS i
JOIN payments AS p ON p.invoice_id = i.invoice_id
WHERE i.invoice_id = 2
ORDER BY p.payment_id;

BEGIN;
INSERT INTO payments
    (payment_id, invoice_id, amount, payment_type, status, paid_at)
VALUES
    (999, 2, 1.00, 'cash', 'completed', CURRENT_TIMESTAMP);
UPDATE invoices SET status = 'overdue' WHERE invoice_id = 2;
ROLLBACK;

SELECT EXISTS (SELECT 1 FROM payments WHERE payment_id = 999)
           AS rolled_back_payment_exists,
       (SELECT status FROM invoices WHERE invoice_id = 2)
           AS invoice_status_after_rollback;

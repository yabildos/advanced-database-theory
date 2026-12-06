-- Run once as administrator, restart PostgreSQL, then execute this file:
-- ALTER SYSTEM SET shared_preload_libraries = 'pg_stat_statements';

CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

SELECT extname, extversion FROM pg_extension
WHERE extname = 'pg_stat_statements';
SHOW shared_preload_libraries;

SELECT pg_stat_statements_reset();

SELECT status, COUNT(*) AS invoice_count, SUM(amount) AS total_amount
FROM invoices GROUP BY status ORDER BY status;
SELECT c.customer_id, c.surname, COUNT(s.subscription_id) AS subscriptions
FROM customers AS c
LEFT JOIN subscriptions AS s ON s.customer_id = c.customer_id
GROUP BY c.customer_id, c.surname ORDER BY c.customer_id;

SELECT d.datname, r.rolname, s.queryid, s.calls, s.rows,
       ROUND(s.total_exec_time::numeric, 3) AS total_exec_ms,
       ROUND(s.mean_exec_time::numeric, 3) AS mean_exec_ms,
       s.shared_blks_hit, s.shared_blks_read, s.query
FROM pg_stat_statements AS s
JOIN pg_database AS d ON d.oid = s.dbid
JOIN pg_roles AS r ON r.oid = s.userid
WHERE d.datname = current_database()
  AND s.query NOT ILIKE '%pg_stat_statements%'
ORDER BY s.total_exec_time DESC, s.queryid
LIMIT 10;

SELECT s.queryid, s.calls, s.rows,
       ROUND(s.total_plan_time::numeric, 3) AS total_plan_ms,
       ROUND(s.total_exec_time::numeric, 3) AS total_exec_ms,
       ROUND(s.mean_exec_time::numeric, 3) AS mean_exec_ms,
       s.shared_blks_hit, s.shared_blks_read, s.query
FROM pg_stat_statements AS s
WHERE s.dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
  AND s.query LIKE 'SELECT status, COUNT(*) AS invoice_count%'
ORDER BY s.calls DESC
LIMIT 1;

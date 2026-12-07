\set ON_ERROR_STOP on

\! /nix/store/pq3hjkbpr14h6ahaw9hwn5ccvbfqwbf6-postgresql-17.11/bin/pg_dump -h /home/nixos/projects/advanced-database-theory -d adt_project --format=custom --compress=6 --no-privileges --file=/home/nixos/projects/advanced-database-theory/project/adt-project.backup
\! ls -lh /home/nixos/projects/advanced-database-theory/project/adt-project.backup
\! /nix/store/pq3hjkbpr14h6ahaw9hwn5ccvbfqwbf6-postgresql-17.11/bin/pg_restore --list /home/nixos/projects/advanced-database-theory/project/adt-project.backup | head -15

DROP DATABASE IF EXISTS adt_project_restored WITH (FORCE);
CREATE DATABASE adt_project_restored;

SELECT datname
FROM pg_database
WHERE datname IN ('adt_project', 'adt_project_restored')
ORDER BY datname;

\! /nix/store/pq3hjkbpr14h6ahaw9hwn5ccvbfqwbf6-postgresql-17.11/bin/pg_restore -h /home/nixos/projects/advanced-database-theory -d adt_project_restored --no-owner --no-privileges --verbose /home/nixos/projects/advanced-database-theory/project/adt-project.backup

\connect adt_project
SELECT 'source' AS database_copy, tablename
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;

SELECT 'source' AS database_copy, service_id, name
FROM services
ORDER BY service_id;

SELECT 'customers' AS table_name, count(*) AS row_count FROM customers
UNION ALL
SELECT 'departments' AS table_name, count(*) AS row_count FROM departments
UNION ALL
SELECT 'employees' AS table_name, count(*) AS row_count FROM employees
UNION ALL
SELECT 'equipment' AS table_name, count(*) AS row_count FROM equipment
UNION ALL
SELECT 'equipment_assignments' AS table_name, count(*) AS row_count FROM equipment_assignments
UNION ALL
SELECT 'equipment_models' AS table_name, count(*) AS row_count FROM equipment_models
UNION ALL
SELECT 'invoices' AS table_name, count(*) AS row_count FROM invoices
UNION ALL
SELECT 'payments' AS table_name, count(*) AS row_count FROM payments
UNION ALL
SELECT 'services' AS table_name, count(*) AS row_count FROM services
UNION ALL
SELECT 'subscriptions' AS table_name, count(*) AS row_count FROM subscriptions
UNION ALL
SELECT 'support_tickets' AS table_name, count(*) AS row_count FROM support_tickets
UNION ALL
SELECT 'tariff_plans' AS table_name, count(*) AS row_count FROM tariff_plans
ORDER BY table_name;

SELECT 'original' AS copy, count(*) AS services_rows FROM services;

\connect adt_project_restored
SELECT 'restored' AS database_copy, tablename
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;

SELECT 'restored' AS database_copy, service_id, name
FROM services
ORDER BY service_id;

SELECT 'customers' AS table_name, count(*) AS row_count FROM customers
UNION ALL
SELECT 'departments' AS table_name, count(*) AS row_count FROM departments
UNION ALL
SELECT 'employees' AS table_name, count(*) AS row_count FROM employees
UNION ALL
SELECT 'equipment' AS table_name, count(*) AS row_count FROM equipment
UNION ALL
SELECT 'equipment_assignments' AS table_name, count(*) AS row_count FROM equipment_assignments
UNION ALL
SELECT 'equipment_models' AS table_name, count(*) AS row_count FROM equipment_models
UNION ALL
SELECT 'invoices' AS table_name, count(*) AS row_count FROM invoices
UNION ALL
SELECT 'payments' AS table_name, count(*) AS row_count FROM payments
UNION ALL
SELECT 'services' AS table_name, count(*) AS row_count FROM services
UNION ALL
SELECT 'subscriptions' AS table_name, count(*) AS row_count FROM subscriptions
UNION ALL
SELECT 'support_tickets' AS table_name, count(*) AS row_count FROM support_tickets
UNION ALL
SELECT 'tariff_plans' AS table_name, count(*) AS row_count FROM tariff_plans
ORDER BY table_name;

SELECT 'restored' AS copy, count(*) AS services_rows FROM services;


\pset pager off

\connect postgres

SELECT current_database() AS source_database;

\connect template1

DROP DATABASE IF EXISTS postgres_copy;

CREATE DATABASE postgres_copy
WITH TEMPLATE postgres;

SELECT datname
FROM pg_database
WHERE datname IN ('postgres', 'postgres_copy')
ORDER BY datname;

\connect postgres

SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema NOT IN ('pg_catalog', 'information_schema')
  AND table_type = 'BASE TABLE'
ORDER BY table_schema, table_name;

\connect postgres_copy

SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema NOT IN ('pg_catalog', 'information_schema')
  AND table_type = 'BASE TABLE'
ORDER BY table_schema, table_name;

SELECT *
FROM public.students
ORDER BY stud_id;

\connect postgres

SELECT count(*) AS original_row_count
FROM public.students;

\connect postgres_copy

SELECT count(*) AS copied_row_count
FROM public.students;

-- Lab work 11: Copying a database
-- Source database: postgres
-- Copy database: postgres_copy

\pset pager off

-- Task 1. Create a copy of the database within the same server.

-- Step 1. Connect to the source database and check its name.
\connect postgres

SELECT current_database() AS source_database;

-- Step 2. Disconnect from the source database by connecting to template1,
-- then create the copy as shown in Lecture 11.
\connect template1

DROP DATABASE IF EXISTS postgres_copy;

CREATE DATABASE postgres_copy
WITH TEMPLATE postgres;

-- Step 3. Check that the copied database was created.
SELECT datname
FROM pg_database
WHERE datname IN ('postgres', 'postgres_copy')
ORDER BY datname;

-- Task 2a. Compare the list of tables in the original database with the
-- list of tables in its copy.

-- Original database.
\connect postgres

SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema NOT IN ('pg_catalog', 'information_schema')
  AND table_type = 'BASE TABLE'
ORDER BY table_schema, table_name;

-- Copied database.
\connect postgres_copy

SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema NOT IN ('pg_catalog', 'information_schema')
  AND table_type = 'BASE TABLE'
ORDER BY table_schema, table_name;

-- Task 2b. Display the full contents of one table in the copied database.
SELECT *
FROM public.students
ORDER BY stud_id;

-- Task 2c. Compare the number of rows in this table in both databases.

-- Original database.
\connect postgres

SELECT count(*) AS original_row_count
FROM public.students;

-- Copied database.
\connect postgres_copy

SELECT count(*) AS copied_row_count
FROM public.students;

-- Task 3. Solution for the error
-- "database is being accessed by other users".
-- Connect to a different database, prohibit new connections to the source,
-- terminate its existing sessions, create the copy, and allow connections
-- again. Run this block instead of Task 1 only when that error occurs.

-- \connect template1
-- ALTER DATABASE postgres WITH ALLOW_CONNECTIONS false;
-- SELECT pg_terminate_backend(pid)
-- FROM pg_stat_activity
-- WHERE datname = 'postgres'
--   AND pid <> pg_backend_pid();
-- DROP DATABASE IF EXISTS postgres_copy;
-- CREATE DATABASE postgres_copy WITH TEMPLATE postgres;
-- ALTER DATABASE postgres WITH ALLOW_CONNECTIONS true;

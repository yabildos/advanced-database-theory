-- Lab work 10: Database Activity Monitoring
-- Database state: previous laboratory work (public.students selected in Lab 9)

\pset pager off
\pset null '(null)'
\pset border 2
\pset linestyle unicode

-- Task 1. Activity information for this database.
SELECT datname, pid, usename, application_name,
       state, left(query, 20) AS query
FROM pg_stat_activity
WHERE datname = current_database()
ORDER BY pid;

-- Description: the row for the current psql session (user nixos, application
-- psql, state active) is the backend executing this monitoring query in the
-- postgres database. PID identifies that server process.

-- Task 2. Active processes and the users who started them.
SELECT pid, usename AS started_by, datname, application_name,
       state, left(query, 20) AS query
FROM pg_stat_activity
WHERE state = 'active'
ORDER BY query_start NULLS LAST, pid;

-- Task 3. Database-level statistics for this database.
SELECT datname, numbackends, xact_commit, xact_rollback,
       blks_read, blks_hit, tup_returned
FROM pg_stat_database
WHERE datname = current_database();

-- Description: for postgres, numbackends is the number of connected backends;
-- xact_commit and xact_rollback count successful and rolled-back transactions;
-- blks_read and blks_hit show disk reads and shared-buffer hits.

-- Task 4. Number of committed and rolled-back transactions.
SELECT datname, xact_commit AS committed_transactions,
       xact_rollback AS rolled_back_transactions
FROM pg_stat_database
WHERE datname = current_database();

-- Explanation: xact_commit is the number of transactions completed normally;
-- xact_rollback is the number terminated by ROLLBACK or an error.

-- Task 5. Table statistics for the table selected in Lab 9.
SELECT schemaname, relname, seq_scan, seq_tup_read,
       idx_scan, idx_tup_fetch, n_tup_ins, n_tup_upd,
       n_tup_del, n_live_tup, n_dead_tup
FROM pg_stat_all_tables
WHERE schemaname = 'public' AND relname = 'students';

-- Description: for public.students, seq_scan/seq_tup_read show sequential
-- access, idx_scan/idx_tup_fetch show index access, n_tup_ins/upd/del show
-- row changes, and n_live_tup/n_dead_tup estimate live/dead rows.

-- Task 6. Tables updated most frequently.
-- The ranking is strictly by n_tup_upd, as required by the wording.
SELECT schemaname, relname, n_tup_upd AS updates
FROM pg_stat_all_tables
WHERE schemaname = 'public'
ORDER BY n_tup_upd DESC, schemaname, relname
LIMIT 10;


-- Task 7. Index statistics for indexes on the table selected in Lab 9.
SELECT schemaname, relname, indexrelname, idx_scan,
       idx_tup_read, idx_tup_fetch
FROM pg_stat_all_indexes
WHERE schemaname = 'public' AND relname = 'students'
ORDER BY indexrelname;

-- Description: idx_scan counts index scans; idx_tup_read and idx_tup_fetch
-- count index entries and table tuples returned by those scans.

-- Task 8. Ten most frequently used indexes.
-- This is the overall pg_stat_all_indexes ranking across all schemas.
SELECT schemaname, relname, indexrelname,
       idx_scan AS index_scans, idx_tup_read, idx_tup_fetch
FROM pg_stat_all_indexes
ORDER BY idx_scan DESC, schemaname, relname, indexrelname
LIMIT 10;


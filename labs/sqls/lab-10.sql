
\pset pager off
\pset null '(null)'
\pset border 2
\pset linestyle unicode

SELECT datname, pid, usename, application_name,
       state, left(query, 20) AS query
FROM pg_stat_activity
WHERE datname = current_database()
ORDER BY pid;

SELECT pid, usename AS started_by, datname, application_name,
       state, left(query, 20) AS query
FROM pg_stat_activity
WHERE state = 'active'
ORDER BY query_start NULLS LAST, pid;

SELECT datname, numbackends, xact_commit, xact_rollback,
       blks_read, blks_hit, tup_returned
FROM pg_stat_database
WHERE datname = current_database();

SELECT datname, xact_commit AS committed_transactions,
       xact_rollback AS rolled_back_transactions
FROM pg_stat_database
WHERE datname = current_database();

SELECT schemaname, relname, seq_scan, seq_tup_read,
       idx_scan, idx_tup_fetch, n_tup_ins, n_tup_upd,
       n_tup_del, n_live_tup, n_dead_tup
FROM pg_stat_all_tables
WHERE schemaname = 'public' AND relname = 'students';

SELECT schemaname, relname, n_tup_upd AS updates
FROM pg_stat_all_tables
WHERE schemaname = 'public'
ORDER BY n_tup_upd DESC, schemaname, relname
LIMIT 10;

SELECT schemaname, relname, indexrelname, idx_scan,
       idx_tup_read, idx_tup_fetch
FROM pg_stat_all_indexes
WHERE schemaname = 'public' AND relname = 'students'
ORDER BY indexrelname;

SELECT schemaname, relname, indexrelname,
       idx_scan AS index_scans, idx_tup_read, idx_tup_fetch
FROM pg_stat_all_indexes
ORDER BY idx_scan DESC, schemaname, relname, indexrelname
LIMIT 10;

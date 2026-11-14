-- Lab work 8: Indexes (individual work)
-- Dataset: Kaggle Incident Response Log
-- Kaggle dataset: vipulshinde/incident-response-log
-- Official file: datasets/devops/incident_event_log.csv

DROP TABLE IF EXISTS incident_event_log CASCADE;

CREATE TABLE incident_event_log (
    number text,
    incident_state text,
    active boolean,
    reassignment_count integer,
    reopen_count integer,
    sys_mod_count integer,
    made_sla boolean,
    caller_id text,
    opened_by text,
    opened_at timestamp,
    sys_created_by text,
    sys_created_at timestamp,
    sys_updated_by text,
    sys_updated_at timestamp,
    contact_type text,
    location text,
    category text,
    subcategory text,
    u_symptom text,
    cmdb_ci text,
    impact text,
    urgency text,
    priority text,
    assignment_group text,
    assigned_to text,
    knowledge boolean,
    u_priority_confirmation boolean,
    notify text,
    problem_id text,
    rfc text,
    vendor text,
    caused_by text,
    closed_code text,
    resolved_by text,
    resolved_at timestamp,
    closed_at timestamp
);

-- The '?' marker in the official CSV represents an unknown value.
SET datestyle = 'DMY';
COPY incident_event_log
FROM '/home/nixos/projects/advanced-database-theory/datasets/devops/incident_event_log.csv'
WITH (FORMAT csv, HEADER true, NULL '?');

ANALYZE incident_event_log;

-- Verify that all data was saved successfully.
SELECT count(*) AS imported_events,
       count(DISTINCT number) AS distinct_incidents,
       count(*) FILTER (WHERE resolved_at IS NOT NULL) AS resolved_events
FROM incident_event_log;

-- Query 1: composite index for a common incident queue lookup.
DROP INDEX IF EXISTS lab08_group_priority_idx;
SELECT number, incident_state, priority, assignment_group, opened_at
FROM incident_event_log
WHERE assignment_group = 'Group 56'
  AND priority = '3 - Moderate'
ORDER BY opened_at DESC
LIMIT 10;

EXPLAIN (ANALYZE, BUFFERS)
SELECT number, incident_state, priority, assignment_group, opened_at
FROM incident_event_log
WHERE assignment_group = 'Group 56'
  AND priority = '3 - Moderate'
ORDER BY opened_at DESC
LIMIT 10;

CREATE INDEX lab08_group_priority_idx
    ON incident_event_log (assignment_group, priority);
ANALYZE incident_event_log;

EXPLAIN (ANALYZE, BUFFERS)
SELECT number, incident_state, priority, assignment_group, opened_at
FROM incident_event_log
WHERE assignment_group = 'Group 56'
  AND priority = '3 - Moderate'
ORDER BY opened_at DESC
LIMIT 10;

-- Query 2: timestamp index for a date/time window.
DROP INDEX IF EXISTS lab08_opened_at_idx;
SELECT number, incident_state, opened_at, assignment_group, priority
FROM incident_event_log
WHERE opened_at >= '29/02/2016 00:00:00'
  AND opened_at < '01/03/2016 00:00:00'
ORDER BY opened_at
LIMIT 10;

EXPLAIN (ANALYZE, BUFFERS)
SELECT number, incident_state, opened_at, assignment_group, priority
FROM incident_event_log
WHERE opened_at >= '29/02/2016 00:00:00'
  AND opened_at < '01/03/2016 00:00:00'
ORDER BY opened_at
LIMIT 10;

CREATE INDEX lab08_opened_at_idx
    ON incident_event_log (opened_at);
ANALYZE incident_event_log;

EXPLAIN (ANALYZE, BUFFERS)
SELECT number, incident_state, opened_at, assignment_group, priority
FROM incident_event_log
WHERE opened_at >= '29/02/2016 00:00:00'
  AND opened_at < '01/03/2016 00:00:00'
ORDER BY opened_at
LIMIT 10;

-- Query 3: numeric index for incidents reassigned many times.
DROP INDEX IF EXISTS lab08_reassignment_idx;
SELECT number, reassignment_count, reopen_count, incident_state, assignment_group
FROM incident_event_log
WHERE reassignment_count >= 8
ORDER BY reassignment_count DESC, number
LIMIT 10;

EXPLAIN (ANALYZE, BUFFERS)
SELECT number, reassignment_count, reopen_count, incident_state, assignment_group
FROM incident_event_log
WHERE reassignment_count >= 8
ORDER BY reassignment_count DESC, number
LIMIT 10;

CREATE INDEX lab08_reassignment_idx
    ON incident_event_log (reassignment_count DESC);
ANALYZE incident_event_log;

EXPLAIN (ANALYZE, BUFFERS)
SELECT number, reassignment_count, reopen_count, incident_state, assignment_group
FROM incident_event_log
WHERE reassignment_count >= 8
ORDER BY reassignment_count DESC, number
LIMIT 10;

-- Query 4: expression index for case-insensitive category filtering.
DROP INDEX IF EXISTS lab08_category_lower_idx;
SELECT number, category, subcategory, incident_state, priority
FROM incident_event_log
WHERE lower(category) = 'category 55'
ORDER BY number
LIMIT 10;

EXPLAIN (ANALYZE, BUFFERS)
SELECT number, category, subcategory, incident_state, priority
FROM incident_event_log
WHERE lower(category) = 'category 55'
ORDER BY number
LIMIT 10;

CREATE INDEX lab08_category_lower_idx
    ON incident_event_log (lower(category));
ANALYZE incident_event_log;

EXPLAIN (ANALYZE, BUFFERS)
SELECT number, category, subcategory, incident_state, priority
FROM incident_event_log
WHERE lower(category) = 'category 55'
ORDER BY number
LIMIT 10;

-- Query 5: partial index for active high-priority incidents.
-- The "before" plan still has lab08_group_priority_idx from Query 1.
-- The comparison therefore measures the additional effect of creating this
-- fifth partial index, while keeping the preceding lab state reproducible.
DROP INDEX IF EXISTS lab08_active_high_priority_idx;
SELECT number, incident_state, active, impact, urgency, priority, assignment_group
FROM incident_event_log
WHERE active = true
  AND priority = '1 - Critical'
ORDER BY sys_mod_count DESC, number
LIMIT 10;

EXPLAIN (ANALYZE, BUFFERS)
SELECT number, incident_state, active, impact, urgency, priority, assignment_group
FROM incident_event_log
WHERE active = true
  AND priority = '1 - Critical'
ORDER BY sys_mod_count DESC, number
LIMIT 10;

CREATE INDEX lab08_active_high_priority_idx
    ON incident_event_log (priority, sys_mod_count DESC)
    WHERE active = true;
ANALYZE incident_event_log;

EXPLAIN (ANALYZE, BUFFERS)
SELECT number, incident_state, active, impact, urgency, priority, assignment_group
FROM incident_event_log
WHERE active = true
  AND priority = '1 - Critical'
ORDER BY sys_mod_count DESC, number
LIMIT 10;

-- Final inventory of the five indexes created for the assignment.
SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename = 'incident_event_log'
ORDER BY indexname;

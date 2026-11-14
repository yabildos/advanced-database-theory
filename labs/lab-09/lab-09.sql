-- Lab work 9: System Catalogs and Information Functions
-- Database state: LWs 5-8; selected group role: Managers; selected table: public.Students

\pset pager off
\pset null '(null)'
\x on

-- Task 1. Properties of one group role.
SELECT rolname, rolsuper, rolinherit, rolcreaterole, rolcreatedb, rolcanlogin,
       rolreplication, rolbypassrls, rolconnlimit, rolpassword, rolvaliduntil,
       rolconfig, oid
FROM pg_roles
WHERE rolname = 'managers';

-- Task 2. Member role and grantor for the selected group role.
SELECT group_role.rolname AS group_role,
       member_role.rolname AS member_role,
       grantor_role.rolname AS granted_by,
       m.admin_option
FROM pg_auth_members AS m
JOIN pg_roles AS group_role ON group_role.oid = m.roleid
JOIN pg_roles AS member_role ON member_role.oid = m.member
JOIN pg_roles AS grantor_role ON grantor_role.oid = m.grantor
WHERE group_role.rolname = 'managers'
ORDER BY member_role.rolname;

-- Task 3. Table privileges held by the selected group role and grantors.
SELECT grantee, table_schema, table_name, privilege_type, is_grantable,
       grantor
FROM information_schema.role_table_grants
WHERE grantee = 'managers'
ORDER BY table_schema, table_name, privilege_type;

-- Task 4. pg_class properties of the selected table.
SELECT c.oid, n.nspname AS schema_name, c.relname, c.relkind, c.relam,
       c.relnatts, c.reltuples, c.relpages, c.relhasindex,
       c.relhasrules, c.relhastriggers, c.relisshared,
       c.relpersistence, c.relowner::regrole AS owner,
       c.relacl
FROM pg_class AS c
JOIN pg_namespace AS n ON n.oid = c.relnamespace
WHERE n.nspname = 'public' AND c.relname = 'students';

-- Task 5. All attributes and NOT NULL status, using the table OID.
WITH target_table AS (
  SELECT c.oid FROM pg_class AS c
  JOIN pg_namespace AS n ON n.oid = c.relnamespace
  WHERE n.nspname = 'public' AND c.relname = 'students'
)
SELECT a.attnum, a.attname, format_type(a.atttypid, a.atttypmod) AS data_type,
       a.attnotnull, a.attidentity, a.attgenerated, a.atthasdef,
       a.attisdropped
FROM pg_attribute AS a
JOIN target_table AS t ON t.oid = a.attrelid
WHERE a.attnum > 0
ORDER BY a.attnum;

-- Task 6. All constraints of the selected table.
SELECT con.oid, con.conname, con.contype,
       pg_get_constraintdef(con.oid, true) AS constraint_definition,
       con.convalidated
FROM pg_constraint AS con
JOIN pg_class AS c ON c.oid = con.conrelid
JOIN pg_namespace AS n ON n.oid = c.relnamespace
WHERE n.nspname = 'public' AND c.relname = 'students'
ORDER BY con.oid;

-- Task 7. Indexes from pg_indexes and pg_class.
SELECT i.indexname, i.indexdef, ic.oid AS index_oid,
       ic.relkind, ic.relam, ic.relpages, ic.reltuples
FROM pg_indexes AS i
JOIN pg_class AS tc ON tc.relname = i.tablename
JOIN pg_namespace AS tn ON tn.oid = tc.relnamespace AND tn.nspname = i.schemaname
JOIN pg_class AS ic ON ic.relname = i.indexname AND ic.relnamespace = tn.oid
WHERE i.schemaname = 'public' AND i.tablename = 'students'
ORDER BY i.indexname;

-- Task 8. Effective privileges for the selected group role and table.
SELECT 'SELECT' AS privilege, has_table_privilege('managers', 'public.Students', 'SELECT') AS granted
UNION ALL SELECT 'INSERT', has_table_privilege('managers', 'public.Students', 'INSERT')
UNION ALL SELECT 'UPDATE', has_table_privilege('managers', 'public.Students', 'UPDATE');


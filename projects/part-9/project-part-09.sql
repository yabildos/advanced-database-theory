-- Project Part 9: System Catalogs and Information Functions

-- 1. Current PostgreSQL version.
SELECT version();

-- 2. Current user.
SELECT current_user;

-- 3. Current database.
SELECT current_database();

-- 4. Previously created roles and their properties.
SELECT rolname, rolsuper, rolinherit, rolcreaterole, rolcreatedb,
       rolcanlogin, rolreplication, rolconnlimit
FROM pg_catalog.pg_roles
WHERE rolname IN ('support_ops_group', 'billing_ops_group',
                  'support_user_1', 'support_user_2',
                  'billing_user_1', 'billing_user_2')
ORDER BY rolname;

-- 5a. Role memberships.
SELECT member_role.rolname AS member,
       group_role.rolname AS granted_role,
       membership.admin_option
FROM pg_catalog.pg_auth_members AS membership
JOIN pg_catalog.pg_roles AS group_role
  ON group_role.oid = membership.roleid
JOIN pg_catalog.pg_roles AS member_role
  ON member_role.oid = membership.member
WHERE group_role.rolname IN ('support_ops_group', 'billing_ops_group')
ORDER BY granted_role, member;

-- 5b. Table privileges granted to the project roles.
SELECT grantee, table_schema, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee IN ('support_ops_group', 'billing_ops_group')
ORDER BY grantee, table_name, privilege_type;

-- 6. All user tables in the current database.
SELECT schemaname, tablename, tableowner
FROM pg_catalog.pg_tables
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
ORDER BY schemaname, tablename;

-- 7. NOT NULL attributes and their tables.
SELECT table_schema, table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public' AND is_nullable = 'NO'
ORDER BY table_name, ordinal_position;

-- 8. Other constraints: primary keys, foreign keys, unique and check constraints.
SELECT n.nspname AS table_schema, c.relname AS table_name,
       con.conname AS constraint_name,
       CASE con.contype WHEN 'p' THEN 'PRIMARY KEY'
            WHEN 'f' THEN 'FOREIGN KEY' WHEN 'u' THEN 'UNIQUE'
            WHEN 'c' THEN 'CHECK' WHEN 'x' THEN 'EXCLUSION' END AS constraint_type,
       pg_get_constraintdef(con.oid, true) AS definition
FROM pg_catalog.pg_constraint AS con
JOIN pg_catalog.pg_class AS c ON c.oid = con.conrelid
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
ORDER BY c.relname, constraint_type, con.conname;

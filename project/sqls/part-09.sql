SELECT version();

SELECT current_user;

SELECT current_database();

SELECT rolname, rolsuper, rolinherit, rolcreaterole, rolcreatedb,
       rolcanlogin, rolreplication, rolconnlimit
FROM pg_catalog.pg_roles
WHERE rolname IN ('support_ops_group', 'billing_ops_group',
                  'support_user_1', 'support_user_2',
                  'billing_user_1', 'billing_user_2',
                  'support_staff', 'billing_staff')
ORDER BY rolname;

SELECT member_role.rolname AS member,
       group_role.rolname AS granted_role,
       membership.admin_option
FROM pg_catalog.pg_auth_members AS membership
JOIN pg_catalog.pg_roles AS group_role
  ON group_role.oid = membership.roleid
JOIN pg_catalog.pg_roles AS member_role
  ON member_role.oid = membership.member
WHERE group_role.rolname IN ('support_ops_group', 'billing_ops_group',
                             'support_staff', 'billing_staff')
ORDER BY granted_role, member;

SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'support_ops_group'
ORDER BY table_name, privilege_type;

SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'billing_ops_group'
ORDER BY table_name, privilege_type;

SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'support_staff'
ORDER BY table_name, privilege_type;

SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'billing_staff'
ORDER BY table_name, privilege_type;

SELECT schemaname, tablename, tableowner
FROM pg_catalog.pg_tables
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
ORDER BY schemaname, tablename;

SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public' AND is_nullable = 'NO'
  AND table_name IN ('customers', 'departments', 'employees', 'equipment')
ORDER BY table_name, ordinal_position;

SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public' AND is_nullable = 'NO'
  AND table_name IN ('equipment_assignments', 'equipment_models', 'invoices', 'payments')
ORDER BY table_name, ordinal_position;

SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public' AND is_nullable = 'NO'
  AND table_name IN ('services', 'subscriptions', 'support_tickets', 'tariff_plans')
ORDER BY table_name, ordinal_position;

SELECT c.relname AS table_name,
       con.conname AS constraint_name,
       CASE con.contype WHEN 'p' THEN 'PRIMARY KEY'
            WHEN 'f' THEN 'FOREIGN KEY' WHEN 'u' THEN 'UNIQUE'
            WHEN 'c' THEN 'CHECK' WHEN 'x' THEN 'EXCLUSION' END AS constraint_type,
       pg_get_constraintdef(con.oid, true) AS definition
FROM pg_catalog.pg_constraint AS con
JOIN pg_catalog.pg_class AS c ON c.oid = con.conrelid
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
WHERE n.nspname = 'public' AND c.relname IN ('customers', 'departments', 'employees', 'equipment')
ORDER BY c.relname, constraint_type, con.conname;

SELECT c.relname AS table_name,
       con.conname AS constraint_name,
       CASE con.contype WHEN 'p' THEN 'PRIMARY KEY'
            WHEN 'f' THEN 'FOREIGN KEY' WHEN 'u' THEN 'UNIQUE'
            WHEN 'c' THEN 'CHECK' WHEN 'x' THEN 'EXCLUSION' END AS constraint_type,
       pg_get_constraintdef(con.oid, true) AS definition
FROM pg_catalog.pg_constraint AS con
JOIN pg_catalog.pg_class AS c ON c.oid = con.conrelid
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
WHERE n.nspname = 'public' AND c.relname IN ('equipment_assignments', 'equipment_models', 'invoices', 'payments')
ORDER BY c.relname, constraint_type, con.conname;

SELECT c.relname AS table_name,
       con.conname AS constraint_name,
       CASE con.contype WHEN 'p' THEN 'PRIMARY KEY'
            WHEN 'f' THEN 'FOREIGN KEY' WHEN 'u' THEN 'UNIQUE'
            WHEN 'c' THEN 'CHECK' WHEN 'x' THEN 'EXCLUSION' END AS constraint_type,
       pg_get_constraintdef(con.oid, true) AS definition
FROM pg_catalog.pg_constraint AS con
JOIN pg_catalog.pg_class AS c ON c.oid = con.conrelid
JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
WHERE n.nspname = 'public' AND c.relname IN ('services', 'subscriptions', 'support_tickets', 'tariff_plans')
ORDER BY c.relname, constraint_type, con.conname;

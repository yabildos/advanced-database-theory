-- Lab 6: PostgreSQL GRANT, REVOKE, and SET ROLE
-- Prerequisite: run this in the Lab 5 database as its owner/superuser.
-- Lab 5 must have created Students, Phd, Departments, Majors, Managers,
-- Teachers, manager_user_1, and teacher_user_1.

-- Task 1: Managers can insert, update, and delete Students rows.
GRANT INSERT, UPDATE, DELETE ON TABLE public.Students TO Managers;

-- Lab 5 removed manager_user_2, so manager_user_1 is the remaining member.
-- The USAGE check confirms this member inherits the group's privileges.
SELECT member.rolname AS managers_member,
       pg_has_role(member.rolname, group_role.rolname, 'USAGE') AS inherits_group_privileges
FROM pg_auth_members AS membership
JOIN pg_roles AS group_role ON group_role.oid = membership.roleid
JOIN pg_roles AS member ON member.oid = membership.member
WHERE group_role.rolname = 'managers';

-- Task 2: Teachers can read only the fname and lname columns of Students.
GRANT SELECT (fname, lname) ON TABLE public.Students TO Teachers;

-- Task 3: Give one Managers user all privileges on Phd.
GRANT ALL PRIVILEGES ON TABLE public.Phd TO manager_user_1;

-- Task 4: Allow all roles to read Departments.
GRANT SELECT ON TABLE public.Departments TO PUBLIC;

-- Task 5: A Teachers user can select Majors and grant that privilege onward.
SELECT pg_has_role('teacher_user_1', 'teachers', 'MEMBER') AS teacher_user_1_is_member;
GRANT SELECT ON TABLE public.Majors TO teacher_user_1 WITH GRANT OPTION;

-- Task 6: Remove UPDATE on Students from the Teachers group role.
-- Lab 5 does not grant UPDATE to Teachers, so grant it temporarily here to
-- demonstrate an effective revoke. Both changes are in one transaction.
BEGIN;
GRANT UPDATE ON TABLE public.Students TO Teachers;
SELECT has_table_privilege('teachers', 'public.Students', 'UPDATE') AS update_before_revoke;
REVOKE UPDATE ON TABLE public.Students FROM Teachers;
SELECT has_table_privilege('teachers', 'public.Students', 'UPDATE') AS update_after_revoke;
COMMIT;

-- Task 7: Verify effective privileges by switching roles.
SET ROLE Managers;
SELECT current_user AS active_role,
       has_table_privilege(current_user, 'public.Students', 'INSERT') AS can_insert_students,
       has_table_privilege(current_user, 'public.Students', 'UPDATE') AS can_update_students,
       has_table_privilege(current_user, 'public.Students', 'DELETE') AS can_delete_students;
RESET ROLE;

SET ROLE manager_user_1;
SELECT current_user AS active_role,
       has_table_privilege(current_user, 'public.Students', 'INSERT') AS inherits_managers_insert,
       has_table_privilege(current_user, 'public.Phd', 'SELECT') AS has_phd_select,
       has_table_privilege(current_user, 'public.Phd', 'INSERT') AS has_phd_insert;
SELECT grantee, privilege_type, is_grantable
FROM information_schema.role_table_grants
WHERE table_schema = 'public'
  AND table_name = 'phd'
  AND grantee = current_user
ORDER BY privilege_type;
RESET ROLE;

SET ROLE Teachers;
SELECT current_user AS active_role,
       has_column_privilege(current_user, 'public.Students', 'fname', 'SELECT') AS can_read_fname,
       has_column_privilege(current_user, 'public.Students', 'lname', 'SELECT') AS can_read_lname,
       has_column_privilege(current_user, 'public.Students', 'stud_id', 'SELECT') AS can_read_stud_id,
       has_table_privilege(current_user, 'public.Students', 'SELECT') AS can_read_all_students,
       has_table_privilege(current_user, 'public.Students', 'UPDATE') AS cannot_update_students;
RESET ROLE;

SET ROLE teacher_user_1;
SELECT current_user AS active_role,
       has_table_privilege(current_user, 'public.Majors', 'SELECT') AS can_select_majors;
SELECT grantee, privilege_type, is_grantable
FROM information_schema.role_table_grants
WHERE table_schema = 'public'
  AND table_name = 'majors'
  AND grantee = current_user
  AND privilege_type = 'SELECT';
RESET ROLE;

-- PUBLIC includes every role; check its grant directly in the privilege catalog.
SELECT grantee, privilege_type
FROM information_schema.role_table_grants
WHERE table_schema = 'public'
  AND table_name = 'departments'
  AND grantee = 'PUBLIC'
  AND privilege_type = 'SELECT';

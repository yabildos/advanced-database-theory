# Lab work 9 — System Catalogs and Information Functions

Database: PostgreSQL database prepared by Labs 5–8. Selected group role: `managers`. Selected table: `public.students`.

The complete SQL is in [lab-09.sql](lab-09.sql). The complete captured query output is in [lab-09-execution.txt](lab-09-execution.txt); each result block is the screenshot-equivalent console capture for the corresponding task.

## Task 1

`pg_roles` shows `managers` is a non-login group role (`rolcanlogin = false`) with ordinary privileges: it is not a superuser, cannot create roles or databases, does not replicate, and does not bypass RLS. It inherits privileges, has unlimited connection count (`-1`), no password and no expiration. Its OID is 16433.

## Task 2

`pg_auth_members` shows member `manager_user_1`; membership was granted by `nixos`, and `admin_option` is false. `manager_user_2` was intentionally removed in Lab 5.

## Task 3

The group has `DELETE`, `INSERT`, and `UPDATE` on `public.students`, all granted by `nixos`; none is grantable onward. These are exactly the privileges granted to `Managers` in Lab 6.

## Task 4

`pg_class` identifies `students` as a permanent ordinary table (`relkind = r`, `relpersistence = p`) in schema `public`, owned by `nixos`. `relnatts = 5` counts user columns, `relhasindex = true` because its primary-key index exists, and `relhasrules = false`. The ACL contains owner privileges and `managers=awd`, corresponding to INSERT, UPDATE, DELETE. `relhastriggers` is true in this cluster because PostgreSQL preserves the historical flag after a trigger existed.

## Task 5

The table OID is 16401. `pg_attribute` lists five user attributes. Only `stud_id` has `attnotnull = true`; this is the primary-key column. `fname`, `lname`, `bdate`, and `major_id` are nullable.

## Task 6

The table has two validated constraints: primary key `students_pkey` on `(stud_id)` and foreign key `students_major_id_fkey` referencing `majors(major_id)`.

## Task 7

`pg_indexes` and `pg_class` show one index for `students`: unique B-tree index `students_pkey` on `stud_id` (OID 16404).

## Task 8

`has_table_privilege('managers', 'public.Students', ...)` returns `SELECT = false`, `INSERT = true`, and `UPDATE = true`. This agrees with `role_table_grants`: the group has INSERT and UPDATE, while SELECT is absent. DELETE also appears in the grants view, although it was not requested by the function check.


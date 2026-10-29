-- Part 5: group roles and login roles.
-- Run as the database owner or administrator. Replace the role names if needed.
-- Passwords are intentionally not stored in this script; set them interactively
-- in psql with \password after creating the login roles.

-- Create the two group roles for this part. The support group inherits role
-- privileges; billing users activate their group explicitly with SET ROLE.
CREATE ROLE support_ops_group NOLOGIN INHERIT;

-- Group role 2: billing operators. Members do not inherit group privileges
-- automatically; they can activate the group role with SET ROLE.
CREATE ROLE billing_ops_group NOLOGIN NOINHERIT;

-- Two individual login roles for each group.
CREATE ROLE support_user_1 LOGIN INHERIT;
CREATE ROLE support_user_2 LOGIN INHERIT;
CREATE ROLE billing_user_1 LOGIN NOINHERIT;
CREATE ROLE billing_user_2 LOGIN NOINHERIT;

-- Add the individual users to their respective group roles.
GRANT support_ops_group TO support_user_1, support_user_2;
GRANT billing_ops_group TO billing_user_1, billing_user_2;

-- Set passwords interactively in psql (not included in report/script):
-- \password support_user_1
-- \password support_user_2
-- \password billing_user_1
-- \password billing_user_2

-- Check role attributes and memberships:
\du


CREATE ROLE support_ops_group NOLOGIN INHERIT;

CREATE ROLE billing_ops_group NOLOGIN NOINHERIT;

CREATE ROLE support_user_1 LOGIN INHERIT;
CREATE ROLE support_user_2 LOGIN INHERIT;
CREATE ROLE billing_user_1 LOGIN NOINHERIT;
CREATE ROLE billing_user_2 LOGIN NOINHERIT;

GRANT support_ops_group TO support_user_1, support_user_2;
GRANT billing_ops_group TO billing_user_1, billing_user_2;

\du

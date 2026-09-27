# PostgreSQL Database Implementation: Telecommunications Company

**Team members:** [WRITE YOUR FULL NAME HERE]

## 1. Subject-area description

The project models the operations of a telecommunications company. The database
stores customers, available services and tariff plans, customer subscriptions,
issued invoices and payments, company equipment assigned to subscriptions, support
tickets, employees, and departments. It can be used to follow a customer's service
from subscription and equipment assignment through billing and technical support.

## 2. ER diagram and normalization

Insert the completed ER diagram here.

The database contains 12 tables: `departments`, `employees`, `customers`,
`services`, `tariff_plans`, `subscriptions`, `invoices`, `payments`,
`equipment_models`, `equipment`, `equipment_assignments`, and
`support_tickets`.

The schema is in Third Normal Form (3NF). Each table represents one subject, every
row is identified by a primary key, and repeating many-to-many information is
separated into its own table. For example, `equipment_assignments` connects pieces
of equipment with subscriptions. Descriptive information about services,
departments, tariff plans, and equipment models is stored only once and referenced
through foreign keys. Therefore, non-key attributes depend on the key, the whole
key, and not on other non-key attributes.

## 3. PostgreSQL implementation and sample data

Insert the complete contents of `../../../database/sql/database.sql` here. The script creates all 12
tables and inserts at least three rows into every table.

## 4. User groups and access rights

### Group 1: Customer support staff

Customer support staff handle customer requests. They have read-write access to
`support_tickets`, so they can create requests, assign employees, change ticket
statuses, and close solved requests.

They have read-only access to `customers`, `subscriptions`, `tariff_plans`,
`services`, `invoices`, `payments`, `equipment_models`, `equipment`,
`equipment_assignments`, `departments`, and `employees`. This information helps
them investigate a problem, but support staff must not change billing, subscription,
equipment, or personnel records.

### Group 2: Billing staff

Billing staff process charges and payments. They have read-write access to
`invoices` and `payments`.

They have read-only access to `customers`, `subscriptions`, `tariff_plans`, and
`services`, because this information is required to identify the customer and
calculate the correct charge. They have no access to `support_tickets`,
`equipment_models`, `equipment`, `equipment_assignments`, `departments`, or
`employees`, because those tables are not required for billing duties.

The SQL implementation of these permissions is provided in
`../../../database/sql/access_control.sql`. The principle of least privilege is used: each group
receives only the permissions needed for its work.

## 5. Database threats and countermeasures

### Unauthorized access and stolen passwords

An attacker could obtain an employee password and read or modify customer personal
and billing information. Countermeasures include strong unique passwords,
multi-factor authentication where available, encrypted connections, regular review
of accounts, and immediate removal of access when an employee leaves. PostgreSQL
roles and least-privilege permissions reduce the damage caused by a compromised
account.

### SQL injection

If an application builds SQL statements by joining untrusted text, an attacker may
read, modify, or delete database data. Applications should use parameterized queries
or prepared statements, validate input, and connect with a restricted database role
instead of a database administrator account.

### Accidental modification or deletion

An employee may update or delete the wrong rows by mistake. Foreign keys, `NOT
NULL`, `UNIQUE`, and `CHECK` constraints prevent some invalid changes. Important
operations should use transactions, access should be divided by job function, and
tested backups should allow data to be restored.

### Hardware failure, software failure, or corrupted storage

A disk or server failure may make the database unavailable or destroy data. The
company should create regular automated backups, keep backup copies on separate
storage, test restoration procedures, monitor hardware, and use replication when
the required availability justifies it.

### Interception or disclosure of personal data

Customer names, email addresses, phone numbers, and payment information may be
exposed while transmitted or through an unnecessary data export. Connections should
use TLS, backups and sensitive exports should be encrypted, access should be logged,
and users should see only the columns and tables required for their roles.

### Malware and denial-of-service attacks

Malware or excessive requests may exhaust server resources and prevent legitimate
users from accessing the system. Countermeasures include security updates, network
firewalls, connection and resource limits, monitoring and alerts, rate limiting in
the application, and an incident-response plan.

## Conclusion

The resulting PostgreSQL database represents the main operations of a
telecommunications company using a normalized 12-table relational schema. Primary
and foreign keys preserve relationships, constraints improve data integrity, sample
records demonstrate the schema, and role-based permissions separate support work
from billing work. Backups, encryption, monitoring, parameterized queries, and the
principle of least privilege address the principal security threats.

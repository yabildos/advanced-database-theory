-- Lab work 7: Transactions (individual work)
-- PostgreSQL implementation follows every task from lab-07-assignment.pdf.

-- Preparation: create a new database before running this file:
-- CREATE DATABASE lab07_transactions;
-- Then connect to it and run this script.

CREATE TABLE Groups (
    group_id INTEGER PRIMARY KEY,
    gname VARCHAR(10)
);

CREATE TABLE Students (
    stud_id INTEGER PRIMARY KEY,
    fname VARCHAR(20),
    lname VARCHAR(20),
    group_id INTEGER REFERENCES Groups(group_id)
);

INSERT INTO Groups VALUES
    (1, 'CSSE-241'),
    (2, 'CSSE-251'),
    (3, 'CSSE-261');

INSERT INTO Students VALUES
    (1, 'A', 'A', 1),
    (2, 'B', 'B', 1),
    (3, 'C', 'C', 2);

-- Task 1: transfer AA and BB to CSSE-251 and CC to CSSE-261.
-- Keep the transaction open and inspect the uncommitted changes.
\echo 'TASK 1: uncommitted transfers'
BEGIN;
UPDATE Students SET group_id = 2 WHERE stud_id IN (1, 2);
UPDATE Students SET group_id = 3 WHERE stud_id = 3;
SELECT s.stud_id, s.fname, s.lname, g.gname
FROM Students AS s
JOIN Groups AS g ON g.group_id = s.group_id
ORDER BY s.stud_id;

-- Task 2: cancel every change from Task 1 and inspect the original data.
\echo 'TASK 2: full rollback'
ROLLBACK;
SELECT s.stud_id, s.fname, s.lname, g.gname
FROM Students AS s
JOIN Groups AS g ON g.group_id = s.group_id
ORDER BY s.stud_id;

-- Task 3: repeat the transfer, but make only CC reversible.
-- The savepoint is placed immediately before CC's transfer.
\echo 'TASK 3: transfer with a savepoint before CC'
BEGIN;
UPDATE Students SET group_id = 2 WHERE stud_id IN (1, 2);
SAVEPOINT before_cc_transfer;
UPDATE Students SET group_id = 3 WHERE stud_id = 3;
SELECT s.stud_id, s.fname, s.lname, g.gname
FROM Students AS s
JOIN Groups AS g ON g.group_id = s.group_id
ORDER BY s.stud_id;

-- Task 4: cancel only CC's transfer and inspect the result.
\echo 'TASK 4: rollback to savepoint'
ROLLBACK TO SAVEPOINT before_cc_transfer;
SELECT s.stud_id, s.fname, s.lname, g.gname
FROM Students AS s
JOIN Groups AS g ON g.group_id = s.group_id
ORDER BY s.stud_id;

-- Task 5: commit the remaining changes and inspect the final data.
\echo 'TASK 5: commit'
COMMIT;
SELECT s.stud_id, s.fname, s.lname, g.gname
FROM Students AS s
JOIN Groups AS g ON g.group_id = s.group_id
ORDER BY s.stud_id;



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

\echo 'TASK 1: uncommitted transfers'
BEGIN;
UPDATE Students SET group_id = 2 WHERE stud_id IN (1, 2);
UPDATE Students SET group_id = 3 WHERE stud_id = 3;
SELECT s.stud_id, s.fname, s.lname, g.gname
FROM Students AS s
JOIN Groups AS g ON g.group_id = s.group_id
ORDER BY s.stud_id;

\echo 'TASK 2: full rollback'
ROLLBACK;
SELECT s.stud_id, s.fname, s.lname, g.gname
FROM Students AS s
JOIN Groups AS g ON g.group_id = s.group_id
ORDER BY s.stud_id;

\echo 'TASK 3: transfer with a savepoint before CC'
BEGIN;
UPDATE Students SET group_id = 2 WHERE stud_id IN (1, 2);
SAVEPOINT before_cc_transfer;
UPDATE Students SET group_id = 3 WHERE stud_id = 3;
SELECT s.stud_id, s.fname, s.lname, g.gname
FROM Students AS s
JOIN Groups AS g ON g.group_id = s.group_id
ORDER BY s.stud_id;

\echo 'TASK 4: rollback to savepoint'
ROLLBACK TO SAVEPOINT before_cc_transfer;
SELECT s.stud_id, s.fname, s.lname, g.gname
FROM Students AS s
JOIN Groups AS g ON g.group_id = s.group_id
ORDER BY s.stud_id;

\echo 'TASK 5: commit'
COMMIT;
SELECT s.stud_id, s.fname, s.lname, g.gname
FROM Students AS s
JOIN Groups AS g ON g.group_id = s.group_id
ORDER BY s.stud_id;

-- SQL extracted from the supplied DOCX.
-- Preparation: create the database tables and insert the assignment data.
CREATE TABLE Departments (
    dep_id INT PRIMARY KEY,
    name VARCHAR(100)
);
CREATE TABLE Majors (
    major_id INT PRIMARY KEY,
    code VARCHAR(10) UNIQUE,
    name VARCHAR(100),
    dep_id INT REFERENCES Departments(dep_id)
);
CREATE TABLE Students (
    stud_id INT PRIMARY KEY,
    fname VARCHAR(20),
    lname VARCHAR(20),
    bdate DATE,
    major_id INT REFERENCES Majors(major_id)
);
CREATE TABLE Phd (
    phd_id INT PRIMARY KEY,
    fname VARCHAR(20),
    lname VARCHAR(20),
    bdate DATE,
    research_topic VARCHAR(200),
    major_id INT REFERENCES Majors(major_id)
);
CREATE TABLE Teachers (
    teach_id INT PRIMARY KEY,
    fname VARCHAR(20),
    lname VARCHAR(20),
    bdate DATE,
    dep_id INT REFERENCES Departments(dep_id)
);
INSERT INTO Departments VALUES
    (1, ' Mathematical and computer modeling'),
    (2, 'Computer Engineering'),
    (3, 'Cybersecurity');
INSERT INTO Majors VALUES
    (1, '6B06101', 'Computer science', 1),
    (2, '6B06112', 'Data science', 1),
    (3, '6B06106', 'Computer Systems and Software Engineering', 2);
INSERT INTO Students VALUES
    (1, 'Alfiya', 'Sugiralieva', '2002-01-01', 1),
    (2, 'Gani', 'Karimov', '2001-02-02', 2),
    (5, 'Abdirahman', 'Kylyshbai', '2001-07-08', 2);
INSERT INTO Students (stud_id, fname, lname) VALUES
    (3, 'Daulet', 'Abildin'),
    (4, 'Alibi', 'Kamidolla');
INSERT INTO Phd VALUES
    (1, 'Ramazan', 'Abildos', '1996-02-01', 'Database systems', 2),
    (2, 'Cezary', 'Sobaniec', '1995-03-04', 'Data security', 1);
INSERT INTO Teachers VALUES
    (1, 'Lyudmila', 'Kozina', '1988-05-01', 1),
    (2, 'Alpar', 'Sultan', '1960-05-04', 2);
-- Task 1: create group roles.
CREATE ROLE Students NOLOGIN;
CREATE ROLE Teachers NOLOGIN;
CREATE ROLE Managers NOLOGIN;
-- Task 2: create two user roles for each group and add them as members.
CREATE ROLE student_user_1 LOGIN PASSWORD 'student_user_1_pass' VALID UNTIL '2027-01-31';
CREATE ROLE student_user_2 LOGIN PASSWORD 'student_user_2_pass' VALID UNTIL '2027-03-31';
GRANT Students TO student_user_1, student_user_2;
CREATE ROLE teacher_user_1 LOGIN PASSWORD 'teacher_user_1_pass' VALID UNTIL '2027-02-28';
CREATE ROLE teacher_user_2 LOGIN PASSWORD 'teacher_user_2_pass' VALID UNTIL '2027-04-30';
GRANT Teachers TO teacher_user_1, teacher_user_2;
CREATE ROLE manager_user_1 LOGIN PASSWORD 'manager_user_1_pass' VALID UNTIL '2027-05-31';
CREATE ROLE manager_user_2 LOGIN PASSWORD 'manager_user_2_pass' VALID UNTIL '2027-06-30';
GRANT Managers TO manager_user_1, manager_user_2;
-- Task 3: edit a user role.
ALTER ROLE student_user_1 VALID UNTIL '2028-01-31';
-- Task 4: rename a user role.
ALTER ROLE student_user_2 RENAME TO student_user_2_renamed;
-- Task 5: delete a user role.
REVOKE Managers FROM manager_user_2;
DROP ROLE manager_user_2;
-- Task 6: check role information.
SELECT rolname FROM pg_roles;

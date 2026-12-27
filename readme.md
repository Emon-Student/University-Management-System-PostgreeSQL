# University Management System

PostgreSQL database project for managing university departments, students, teachers, courses, and student course enrollments. It includes the complete database schema, sample data, ALTER TABLE practice tasks, filtering and sorting queries, and all major JOIN types.

The repository also contains a separate product requirements document for a future multi-tenant SaaS university platform. The current SQL project implements the five-table database shown in the DrawSQL ERD; the SaaS PRD is future planning and is not implemented by the SQL file.

- **DrawSQL ERD:** [University Management System](https://drawsql.app/teams/emon-hossain-hira/diagrams/university-management-system)
- **Database:** PostgreSQL
- **Main SQL file:** [queries.sql](./queries.sql)
- **Future product document:** [Making_Project.md](./Making_Project.md)

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [ERD and Relationships](#erd-and-relationships)
3. [Database Schema](#database-schema)
4. [Complete Sample Data](#complete-sample-data)
5. [Setup and Running](#setup-and-running)
6. [ALTER TABLE Practice](#alter-table-practice)
7. [SELECT and Filtering Practice](#select-and-filtering-practice)
8. [Sorting and Pagination Practice](#sorting-and-pagination-practice)
9. [JOIN Practice](#join-practice)
10. [Database Summary](#database-summary)
11. [Notes and Observations](#notes-and-observations)
12. [Future UniManage SaaS Plan](#future-unimanage-saas-plan)

---

## Project Overview

This project is a practical PostgreSQL exercise that demonstrates:

- Database and table creation
- Primary and foreign keys
- `SERIAL` generated IDs
- Unique, NOT NULL, CHECK, and default constraints
- One-to-many relationships
- Many-to-many-style enrollment through a junction table
- Data insertion and retrieval
- Column and constraint modification
- `SELECT`, `WHERE`, aliases, `DISTINCT`, `LIKE`, `ILIKE`, `BETWEEN`
- `AND`, `OR`, and `NOT`
- Sorting with `ORDER BY`
- `LIMIT`, `OFFSET`, and pagination
- `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, `FULL OUTER JOIN`, and `CROSS JOIN`

---

## ERD and Relationships

![University Management System ERD](https://drawsql.app/teams/emon-hossain-hira/diagrams/university-management-system/screenshots/opengraph.png)

The diagram contains five tables:

| Table | Purpose |
|---|---|
| `departments` | Stores university departments and locations |
| `students` | Stores student profiles and department assignments |
| `teachers` | Stores teacher profiles, salaries, and department assignments |
| `courses` | Stores course titles, codes, credits, departments, and assigned teachers |
| `enrollments` | Stores each student-course enrollment and the final grade |

### Relationships

```text
departments 1 ─── N students
departments 1 ─── N teachers
departments 1 ─── N courses

teachers    1 ─── N courses

students    N ─── N courses
             through enrollments

students 1 ─── N enrollments
courses  1 ─── N enrollments
```

- One department can have many students.
- One department can have many teachers.
- One department can offer many courses.
- One teacher can teach many courses.
- A student can enroll in many courses.
- A course can have many students.
- `enrollments` is the junction table that connects students and courses.
- `(std_id, course_id)` is unique, so the same student cannot enroll in the same course twice.
- `enrollments.grade` is nullable until a grade is assigned.

---

## Database Schema

### Create the database

```sql
CREATE DATABASE university_db;
```

Run all table creation queries after connecting to `university_db`.

### Departments

```sql
CREATE TABLE IF NOT EXISTS departments (
    id SERIAL PRIMARY KEY NOT NULL,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

### Students

```sql
CREATE TABLE IF NOT EXISTS students (
    id SERIAL PRIMARY KEY NOT NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    dob DATE NOT NULL,
    dept_id INT NOT NULL REFERENCES departments(id),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

### Teachers

```sql
CREATE TABLE IF NOT EXISTS teachers (
    id SERIAL PRIMARY KEY NOT NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    salary NUMERIC(10, 2) CHECK (salary >= 0) NOT NULL,
    dept_id INT NOT NULL REFERENCES departments(id),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

### Courses

```sql
CREATE TABLE IF NOT EXISTS courses (
    id SERIAL PRIMARY KEY NOT NULL,
    title VARCHAR(150) UNIQUE NOT NULL,
    course_code VARCHAR(20) UNIQUE NOT NULL,
    credit NUMERIC(3, 1) CHECK (credit > 0) NOT NULL,
    dept_id INT NOT NULL REFERENCES departments(id),
    teach_id INT NOT NULL REFERENCES teachers(id),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

### Enrollments

```sql
CREATE TABLE IF NOT EXISTS enrollments (
    id SERIAL PRIMARY KEY NOT NULL,
    std_id INT NOT NULL REFERENCES students(id),
    course_id INT NOT NULL REFERENCES courses(id),
    enrollment_date DATE NOT NULL,
    grade VARCHAR(2) CHECK (
        grade IN ('A', 'A+', 'A-', 'B', 'C', 'D', 'F')
    ),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (std_id, course_id)
);
```

### Constraint summary

| Table | Column | Constraint |
|---|---|---|
| Departments | `id` | Primary key, `SERIAL` |
| Students | `id` | Primary key, `SERIAL` |
| Students | `email` | Unique, NOT NULL |
| Students | `phone` | NOT NULL |
| Students | `dept_id` | Foreign key to `departments(id)` |
| Teachers | `id` | Primary key, `SERIAL` |
| Teachers | `email` | Unique, NOT NULL |
| Teachers | `salary` | Must be greater than or equal to 0 |
| Teachers | `dept_id` | Foreign key to `departments(id)` |
| Courses | `id` | Primary key, `SERIAL` |
| Courses | `title` | Unique, NOT NULL |
| Courses | `course_code` | Unique, NOT NULL |
| Courses | `credit` | Must be greater than 0 |
| Courses | `dept_id` | Foreign key to `departments(id)` |
| Courses | `teach_id` | Foreign key to `teachers(id)` |
| Enrollments | `id` | Primary key, `SERIAL` |
| Enrollments | `std_id` | Foreign key to `students(id)` |
| Enrollments | `course_id` | Foreign key to `courses(id)` |
| Enrollments | `grade` | `A`, `A+`, `A-`, `B`, `C`, `D`, or `F` |
| Enrollments | `std_id`, `course_id` | Unique together |

---

## Complete Sample Data

### 1. Departments

```sql
INSERT INTO departments (name, location)
VALUES
    ('Computer Science & Engineering', 'Building A'),
    ('Electrical & Electronic Engineering', 'Building B'),
    ('Business Administration', 'Building C'),
    ('Civil Engineering', 'Building D'),
    ('English', 'Building E');
```

| id | name | location |
|---:|---|---|
| 1 | Computer Science & Engineering | Building A |
| 2 | Electrical & Electronic Engineering | Building B |
| 3 | Business Administration | Building C |
| 4 | Civil Engineering | Building D |
| 5 | English | Building E |

### 2. Students

```sql
INSERT INTO students (name, email, phone, dob, dept_id)
VALUES
    ('Rahim Ahmed', 'rahim@gmail.com', '01712345678', '2003-05-12', 1),
    ('Karim Hasan', 'karim@gmail.com', '01812345678', '2002-08-20', 2),
    ('Nusrat Jahan', 'nusrat@gmail.com', '01912345678', '2003-01-15', 3),
    ('Sakib Hossain', 'sakib@gmail.com', '01612345678', '2002-11-25', 4),
    ('Fatema Akter', 'fatema@gmail.com', '01512345678', '2003-07-10', 5);
```

| id | name | email | phone | dob | dept_id |
|---:|---|---|---|---|---:|
| 1 | Rahim Ahmed | rahim@gmail.com | 01712345678 | 2003-05-12 | 1 |
| 2 | Karim Hasan | karim@gmail.com | 01812345678 | 2002-08-20 | 2 |
| 3 | Nusrat Jahan | nusrat@gmail.com | 01912345678 | 2003-01-15 | 3 |
| 4 | Sakib Hossain | sakib@gmail.com | 01612345678 | 2002-11-25 | 4 |
| 5 | Fatema Akter | fatema@gmail.com | 01512345678 | 2003-07-10 | 5 |

### 3. Teachers

```sql
INSERT INTO teachers (name, email, salary, dept_id)
VALUES
    ('Dr. Arif Rahman', 'arif@gmail.com', 75000.00, 1),
    ('Prof. Nusrat Karim', 'nusrat.karim@gmail.com', 68000.00, 2),
    ('Dr. Mahmud Hasan', 'mahmud@gmail.com', 82000.00, 3),
    ('Md. Saiful Islam', 'saiful@gmail.com', 62000.00, 4),
    ('Farhana Akter', 'farhana@gmail.com', 58000.00, 5);
```

| id | name | email | salary | dept_id |
|---:|---|---|---:|---:|
| 1 | Dr. Arif Rahman | arif@gmail.com | 75000.00 | 1 |
| 2 | Prof. Nusrat Karim | nusrat.karim@gmail.com | 68000.00 | 2 |
| 3 | Dr. Mahmud Hasan | mahmud@gmail.com | 82000.00 | 3 |
| 4 | Md. Saiful Islam | saiful@gmail.com | 62000.00 | 4 |
| 5 | Farhana Akter | farhana@gmail.com | 58000.00 | 5 |

### 4. Courses

```sql
INSERT INTO courses (title, course_code, credit, dept_id, teach_id)
VALUES
    ('Introduction to Programming', 'CSE-101', 3.0, 1, 1),
    ('Electrical Circuit Analysis', 'EEE-201', 3.0, 2, 2),
    ('Principles of Management', 'BBA-101', 3.0, 3, 3),
    ('Engineering Mechanics', 'CE-101', 3.0, 4, 4),
    ('English Composition', 'ENG-101', 3.0, 5, 5);
```

| id | title | course_code | credit | dept_id | teach_id |
|---:|---|---|---:|---:|---:|
| 1 | Introduction to Programming | CSE-101 | 3.0 | 1 | 1 |
| 2 | Electrical Circuit Analysis | EEE-201 | 3.0 | 2 | 2 |
| 3 | Principles of Management | BBA-101 | 3.0 | 3 | 3 |
| 4 | Engineering Mechanics | CE-101 | 3.0 | 4 | 4 |
| 5 | English Composition | ENG-101 | 3.0 | 5 | 5 |

### 5. Enrollments

```sql
INSERT INTO enrollments (std_id, course_id, enrollment_date, grade)
VALUES
    (1, 1, '2026-01-10', 'A+'),
    (2, 2, '2026-01-12', 'A'),
    (3, 3, '2026-01-15', 'A-'),
    (4, 4, '2026-01-18', 'B'),
    (5, 5, '2026-01-20', NULL);
```

| id | std_id | course_id | enrollment_date | grade |
|---:|---:|---:|---|---|
| 1 | 1 | 1 | 2026-01-10 | A+ |
| 2 | 2 | 2 | 2026-01-12 | A |
| 3 | 3 | 3 | 2026-01-15 | A- |
| 4 | 4 | 4 | 2026-01-18 | B |
| 5 | 5 | 5 | 2026-01-20 | NULL |

---

## Setup and Running

### 1. Install PostgreSQL

Install PostgreSQL and make sure `psql` or a PostgreSQL GUI such as pgAdmin is available.

### 2. Connect to PostgreSQL

```bash
psql -U postgres
```

### 3. Create and select the database

```sql
CREATE DATABASE university_db;
```

```bash
\c university_db
```

In pgAdmin, select `university_db` as the active query database.

### 4. Run `queries.sql`

Open [queries.sql](./queries.sql) and execute it section by section. The file contains setup queries, sample inserts, practice exercises, and JOIN examples.

### 5. Verify the tables

```sql
SELECT * FROM departments;
SELECT * FROM students;
SELECT * FROM teachers;
SELECT * FROM courses;
SELECT * FROM enrollments;
```

---

## ALTER TABLE Practice

### Change phone size

The practice changes `phone` from `VARCHAR(20)` to `VARCHAR(30)` and then back to `VARCHAR(20)`.

```sql
ALTER TABLE students
ALTER COLUMN phone TYPE VARCHAR(30);

ALTER TABLE students
ALTER COLUMN phone TYPE VARCHAR(20);
```

### Add and remove NOT NULL

```sql
ALTER TABLE students
ALTER COLUMN phone SET NOT NULL;

ALTER TABLE students
ALTER COLUMN phone DROP NOT NULL;
```

### Rename a column

```sql
ALTER TABLE students
RENAME COLUMN phone TO contact_number;

ALTER TABLE students
RENAME COLUMN contact_number TO phone;
```

### Rename a table

```sql
ALTER TABLE students
RENAME TO university_students;

ALTER TABLE university_students
RENAME TO students;
```

### Add and remove a column

```sql
ALTER TABLE students
ADD COLUMN address VARCHAR(150);

ALTER TABLE students
DROP COLUMN address;
```

### Add and remove a default value

```sql
ALTER TABLE students
ALTER COLUMN phone SET DEFAULT 'N/A';

ALTER TABLE students
ALTER COLUMN phone DROP DEFAULT;
```

### Email NOT NULL constraint

```sql
ALTER TABLE students
ALTER COLUMN email DROP NOT NULL;

ALTER TABLE students
ALTER COLUMN email SET NOT NULL;
```

### Name CHECK constraints

Minimum name length of 3 characters:

```sql
ALTER TABLE students
ADD CONSTRAINT name_length
CHECK (LENGTH(name) >= 3);
```

Name length greater than 3:

```sql
ALTER TABLE students
ADD CONSTRAINT name_length
CHECK (LENGTH(name) > 3);
```

Remove the constraint:

```sql
ALTER TABLE students
DROP CONSTRAINT name_length;
```

Replace the constraint with a minimum length of 5:

```sql
ALTER TABLE students
DROP CONSTRAINT name_length;

ALTER TABLE students
ADD CONSTRAINT name_length
CHECK (LENGTH(name) >= 5);
```

### Add multiple columns

```sql
ALTER TABLE students
ADD COLUMN practice_age INT,
ADD COLUMN practice_note TEXT;
```

### Phone UNIQUE constraint

```sql
ALTER TABLE students
ADD CONSTRAINT uq_students_phone UNIQUE (phone);

ALTER TABLE students
DROP CONSTRAINT uq_students_phone;

ALTER TABLE students
RENAME CONSTRAINT uq_students_phone TO unique_student_phone;
```

### Rename and configure the database

```sql
ALTER DATABASE university_db
RENAME TO unimanage_db;

ALTER DATABASE unimanage_db
RENAME TO university_db;

ALTER DATABASE university_db
OWNER TO admin;

ALTER DATABASE university_db
SET timezone TO 'Asia/Dhaka';
```

The database owner and the `admin` role must exist before running `OWNER TO admin`.

---

## SELECT and Filtering Practice

### Select specific columns

```sql
SELECT title, course_code FROM courses;
```

### DISTINCT

```sql
SELECT DISTINCT credit FROM courses;

SELECT DISTINCT dept_id, credit FROM courses;
```

Practice note: the original file comments say to show distinct locations, but the implemented DISTINCT example retrieves distinct course credits. It is therefore useful to use the following corrected location query:

```sql
SELECT DISTINCT location FROM departments;
```

### Column alias

```sql
SELECT title AS "course_title" FROM courses;
```

### Table alias

```sql
SELECT title, course_code
FROM courses AS "c";
```

### WHERE comparisons

```sql
-- Credit equals 3
SELECT * FROM courses
WHERE credit = 3;

-- Credit does not equal 3
SELECT * FROM courses
WHERE credit != 3;

-- Credit is greater than 2 and less than 4
SELECT * FROM courses
WHERE credit > 2 AND credit < 4;

-- Credit is 3 or department ID is 2
SELECT * FROM courses
WHERE credit = 3 OR dept_id = 2;

-- NOT
SELECT * FROM courses
WHERE NOT credit = 3;
```

### BETWEEN

```sql
SELECT * FROM courses
WHERE credit BETWEEN 2 AND 4;

SELECT * FROM courses
WHERE dept_id BETWEEN 4 AND 5;
```

### LIKE

```sql
SELECT * FROM courses
WHERE title LIKE 'D%';
```

`LIKE 'D%'` finds titles beginning with uppercase `D`. The current sample course titles do not include an uppercase `D` title.

### ILIKE

```sql
SELECT * FROM courses
WHERE title ILIKE '%database%';
```

`ILIKE` is case-insensitive. The original practice uses `ILIKE 'database'`, which matches only if the entire title is exactly `database`. The `%` pattern is more useful for searching for `database` inside a course title.

---

## Sorting and Pagination Practice

### Sort salaries from highest to lowest

```sql
SELECT * FROM teachers
ORDER BY salary DESC;
```

### Sort salaries from lowest to highest

```sql
SELECT * FROM teachers
ORDER BY salary ASC;
```

### Sort by department and then salary

```sql
SELECT * FROM teachers
ORDER BY dept_id ASC, salary DESC;
```

### LIMIT

```sql
SELECT * FROM teachers
LIMIT 3;
```

### OFFSET

```sql
SELECT * FROM teachers
OFFSET 2;
```

### LIMIT and OFFSET together

```sql
SELECT * FROM teachers
LIMIT 3 OFFSET 2;
```

Pagination example:

```sql
-- Page 1: 5 rows
SELECT * FROM teachers
LIMIT 5 OFFSET 0;

-- Page 2: 5 rows
SELECT * FROM teachers
LIMIT 5 OFFSET 5;
```

---

## JOIN Practice

### INNER JOIN: teachers and departments

```sql
SELECT
    t.name AS "Teacher Name",
    d.name AS "Department Name"
FROM departments AS d
INNER JOIN teachers AS t ON d.id = t.dept_id;
```

### INNER JOIN: courses and teachers

```sql
SELECT
    c.title AS "Course_Title",
    t.name AS "Teacher_Name",
    c.credit AS "Course_Credit"
FROM courses AS c
INNER JOIN teachers AS t ON c.teach_id = t.id;
```

### INNER JOIN: enrollments and courses

```sql
SELECT
    e.std_id AS "Student_ID",
    c.title AS "Course Title",
    e.grade AS "Course Grade"
FROM enrollments AS e
INNER JOIN courses AS c ON e.course_id = c.id;
```

### INNER JOIN: three tables

```sql
SELECT
    s.name AS "Student_Name",
    c.title AS "Course_Title",
    e.grade AS "Grade"
FROM enrollments AS e
INNER JOIN students AS s ON e.std_id = s.id
INNER JOIN courses AS c ON e.course_id = c.id;
```

### LEFT JOIN: departments and teachers

```sql
SELECT
    d.name AS "Department_Name",
    t.name AS "Teacher_Name"
FROM departments AS d
LEFT JOIN teachers AS t ON d.id = t.dept_id;
```

This returns every department, including departments without teachers.

### LEFT JOIN: students and departments

```sql
SELECT
    s.name AS "Student_Name",
    d.name AS "Department_Name"
FROM students AS s
LEFT JOIN departments AS d ON d.id = s.dept_id;
```

### LEFT JOIN: courses and teachers

```sql
SELECT
    c.title AS "Course_Title",
    t.name AS "Teacher_Name",
    c.credit AS "Course_Credit"
FROM courses AS c
LEFT JOIN teachers AS t ON c.teach_id = t.id;
```

### LEFT JOIN: enrollments and courses

```sql
SELECT
    e.std_id AS "Student_ID",
    c.title AS "Course_Title",
    e.grade AS "Grade"
FROM enrollments AS e
LEFT JOIN courses AS c ON e.course_id = c.id;
```

### RIGHT JOIN: departments and teachers

```sql
SELECT
    d.name AS "Department_Name",
    t.name AS "Teacher_Name"
FROM departments AS d
RIGHT JOIN teachers AS t ON d.id = t.dept_id;
```

This returns every teacher, even if a department match is missing.

### RIGHT JOIN: courses and teachers

```sql
SELECT
    c.title AS "Course_Title",
    t.name AS "Teacher_Name",
    c.credit AS "Course_Credit"
FROM courses AS c
RIGHT JOIN teachers AS t ON c.teach_id = t.id;
```

### RIGHT JOIN: enrollments and courses

```sql
SELECT
    e.std_id AS "Student_ID",
    c.title AS "Course_Title",
    e.grade AS "Grade"
FROM enrollments AS e
RIGHT JOIN courses AS c ON e.course_id = c.id;
```

### RIGHT JOIN: students and enrollments

```sql
SELECT
    s.name AS "Student_Name",
    e.course_id AS "Course_ID",
    e.grade AS "Grade"
FROM students AS s
RIGHT JOIN enrollments AS e ON s.id = e.std_id;
```

### FULL OUTER JOIN: departments and teachers

```sql
SELECT
    d.name AS "Department_Name",
    t.name AS "Teacher_Name"
FROM departments AS d
FULL OUTER JOIN teachers AS t ON d.id = t.dept_id;
```

This returns all departments and all teachers, including unmatched rows.

### FULL OUTER JOIN: students and enrollments

```sql
SELECT
    s.name AS "Student_Name",
    e.course_id AS "Course_ID",
    e.grade AS "Grade"
FROM students AS s
FULL OUTER JOIN enrollments AS e ON s.id = e.std_id;
```

### CROSS JOIN: departments and teachers

The original `queries.sql` keeps this example commented out. A cross join returns every department paired with every teacher:

```sql
SELECT
    d.name AS "Department_Name",
    t.name AS "Teacher_Name"
FROM departments AS d
CROSS JOIN teachers AS t;
```

### CROSS JOIN: students and courses

```sql
SELECT
    s.name AS "Student_Name",
    c.title AS "Course_Title",
    c.credit AS "Course_Credit"
FROM students AS s
CROSS JOIN courses AS c;
```

A `CROSS JOIN` has no `ON` condition. It returns the Cartesian product of both tables and is generally not used as an enrollment or report join without an additional filter.

---

## Database Summary

| Item | Value |
|---|---:|
| Tables created | 5 |
| Department records | 5 |
| Student records | 5 |
| Teacher records | 5 |
| Course records | 5 |
| Enrollment records | 5 |
| Total initial records | 25 |

The five table totals are 5 records per table, for 25 total initial rows.

### Created timestamp behavior

`created_at` and `updated_at` are not included in the `INSERT` statements.

PostgreSQL supplies their values automatically through:

```sql
DEFAULT CURRENT_TIMESTAMP
```

The timestamps are therefore generated by the database when a row is inserted.

---

## Notes and Observations

1. Foreign keys use `REFERENCES` and reject most invalid department, teacher, student, or course relationships.
2. `SERIAL` automatically generates a new integer ID for each inserted row.
3. `UNIQUE` on `email` prevents duplicate student or teacher email addresses.
4. `UNIQUE (std_id, course_id)` prevents duplicate student enrollment in the same course.
5. `grade` is nullable, so an enrollment can exist before a grade is assigned.
6. The ERD shows a course credit as `smallint`, while the SQL implementation uses `NUMERIC(3,1)`.
7. The SQL implementation uses `NUMERIC(3,1)` so values such as `3.0` are possible.
8. The ERD includes an enrollment `UNIQUE (std_id, course_id)` label, matching the SQL implementation.
9. The ERD and SQL use `A`, `A+`, `A-`, `B`, `C`, `D`, and `F` as grade values.
10. The SQL file includes both final queries and intermediate practice attempts. Run only the intended final result where a practice repeats a column or constraint operation.
11. Avoid running destructive rename or constraint examples unless the original object still exists in the intended state.
12. `ALTER DATABASE ... OWNER TO admin` requires the `admin` role to exist.
13. `ALTER DATABASE` must be run with appropriate PostgreSQL privileges.
14. `CROSS JOIN` examples must be filtered or used carefully because they produce every possible combination.
15. The existing ERD is viewable publicly, but editing requires DrawSQL edit access.

---

## Future UniManage SaaS Plan

[Making_Project.md](./Making_Project.md) contains a complete future product requirements document for **UniManage**, a separate multi-tenant SaaS application.

Its main planned scope is:

- Public and private university customers
- Initial market focus in Bangladesh
- Platform and university administrator roles
- Registrar, department head, teacher, and student personas
- Shared PostgreSQL database with tenant isolation
- Tenant-scoped students, teachers, departments, courses, and academic records
- Authentication and account management
- Role-based access control
- Department, student, teacher, and course management
- Academic terms and course offerings
- Enrollment approval and capacity control
- Attendance and assessment management
- Grade publishing
- Academic reporting
- Notifications
- Security, data isolation, performance, reliability, scalability, privacy, and accessibility requirements
- PostgreSQL Row-Level Security as an additional isolation option
- MVP-first development and future AI integration

This SaaS document should not be confused with the implemented PostgreSQL learning project. The current SQL repository has no application server, frontend, authentication system, tenant tables, attendance tables, assessment tables, or SaaS deployment configuration.

---

## Project Files

| File | Purpose |
|---|---|
| [queries.sql](./queries.sql) | Database schema, sample data, ALTER practice, filtering, sorting, pagination, and JOIN practice |
| [Making_Project.md](./Making_Project.md) | Future UniManage SaaS Product Requirements Document |
| [readme.md](./readme.md) | Complete project documentation |

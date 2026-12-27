<div align="center">

# University Management System

**A PostgreSQL learning project covering schema design, constraints, queries and JOINs**

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/Language-SQL-f29111?style=for-the-badge)
![Tables](https://img.shields.io/badge/Tables-5-2ea44f?style=for-the-badge)
![Sample rows](https://img.shields.io/badge/Sample_Rows-25-8250df?style=for-the-badge)

[ERD](https://drawsql.app/teams/emon-hossain-hira/diagrams/university-management-system) · [SQL File](./queries.sql) · [SaaS PRD](./Making_Project.md)

</div>

---

## Table of Contents

- [Overview](#overview)
- [Quick Start](#quick-start)
- [Database Design](#database-design)
- [Schema](#schema)
- [Sample Data](#sample-data)
- [ALTER TABLE Practice](#alter-table-practice)
- [Filtering](#filtering)
- [Sorting and Pagination](#sorting-and-pagination)
- [JOINs](#joins)
- [Notes](#notes)
- [Roadmap](#roadmap)
- [Project Files](#project-files)

---

## Overview

This project manages university **departments, students, teachers, courses and enrollments**.

| Topic           | What you practice                                                            |
| --------------- | ---------------------------------------------------------------------------- |
| **Design**      | Primary keys, foreign keys, one-to-many and many-to-many relationships       |
| **Constraints** | `UNIQUE`, `NOT NULL`, `CHECK`, `DEFAULT`                                     |
| **Changes**     | `ALTER TABLE`, `ALTER DATABASE`                                              |
| **Querying**    | `WHERE`, `DISTINCT`, aliases, `LIKE`, `ILIKE`, `BETWEEN`, `AND`, `OR`, `NOT` |
| **Ordering**    | `ORDER BY`, `LIMIT`, `OFFSET`, pagination                                    |
| **Joins**       | `INNER`, `LEFT`, `RIGHT`, `FULL OUTER`, `CROSS`                              |

> [!NOTE]
> The repository also has a requirements document for a future SaaS platform. It is **not** implemented by the SQL file. See [Roadmap](#roadmap).

---

## Quick Start

**Requirements:** PostgreSQL with `psql` or pgAdmin.

```bash
# 1. Connect to PostgreSQL
psql -U postgres
```

```sql
-- 2. Create the database
CREATE DATABASE university_db;

-- 3. Switch to it (psql command)
\c university_db
```

4. Open [`queries.sql`](./queries.sql) and run it **section by section**. In pgAdmin, first select `university_db` as the query database.

```sql
-- 5. Verify
SELECT * FROM departments;
SELECT * FROM students;
SELECT * FROM teachers;
SELECT * FROM courses;
SELECT * FROM enrollments;
```

> [!WARNING]
> `queries.sql` includes practice attempts that repeat a column or constraint operation. Do not run the whole file at once.

---

## Database Design

```mermaid
erDiagram
    departments ||--o{ students : has
    departments ||--o{ teachers : employs
    departments ||--o{ courses : offers
    teachers    ||--o{ courses : teaches
    students    ||--o{ enrollments : makes
    courses     ||--o{ enrollments : receives

    departments {
        int id PK
        varchar name
        varchar location
    }
    students {
        int id PK
        varchar name
        varchar email UK
        varchar phone
        date dob
        int dept_id FK
    }
    teachers {
        int id PK
        varchar name
        varchar email UK
        numeric salary
        int dept_id FK
    }
    courses {
        int id PK
        varchar title UK
        varchar course_code UK
        numeric credit
        int dept_id FK
        int teach_id FK
    }
    enrollments {
        int id PK
        int std_id FK
        int course_id FK
        date enrollment_date
        varchar grade
    }
```

| Table         | Stores                                          |
| ------------- | ----------------------------------------------- |
| `departments` | Departments and their locations                 |
| `students`    | Student profiles and department                 |
| `teachers`    | Teacher profiles, salary and department         |
| `courses`     | Title, code, credit, department and teacher     |
| `enrollments` | Which student takes which course, and the grade |

`students` and `courses` have a **many-to-many** relationship through `enrollments`. Every table also has `created_at` and `updated_at`.

---

## Schema

Create the tables in this order, because later tables reference earlier ones.

<details>
<summary><b>1. departments</b></summary>

```sql
CREATE TABLE IF NOT EXISTS departments (
    id SERIAL PRIMARY KEY NOT NULL,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

</details>

<details>
<summary><b>2. students</b></summary>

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

</details>

<details>
<summary><b>3. teachers</b></summary>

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

</details>

<details>
<summary><b>4. courses</b></summary>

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

</details>

<details>
<summary><b>5. enrollments</b></summary>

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

</details>

### Key rules

- A student cannot enroll in the same course twice.
- `grade` can be `NULL` until it is assigned.
- `salary` must be `0` or more, and `credit` must be more than `0`.

---

## Sample Data

Five rows per table, 25 rows in total. The IDs below assume a **fresh database**.

<details>
<summary><b>Show INSERT statements</b></summary>

```sql
INSERT INTO departments (name, location)
VALUES
    ('Computer Science & Engineering', 'Building A'),
    ('Electrical & Electronic Engineering', 'Building B'),
    ('Business Administration', 'Building C'),
    ('Civil Engineering', 'Building D'),
    ('English', 'Building E');

INSERT INTO students (name, email, phone, dob, dept_id)
VALUES
    ('Rahim Ahmed', 'rahim@gmail.com', '01712345678', '2003-05-12', 1),
    ('Karim Hasan', 'karim@gmail.com', '01812345678', '2002-08-20', 2),
    ('Nusrat Jahan', 'nusrat@gmail.com', '01912345678', '2003-01-15', 3),
    ('Sakib Hossain', 'sakib@gmail.com', '01612345678', '2002-11-25', 4),
    ('Fatema Akter', 'fatema@gmail.com', '01512345678', '2003-07-10', 5);

INSERT INTO teachers (name, email, salary, dept_id)
VALUES
    ('Dr. Arif Rahman', 'arif@gmail.com', 75000.00, 1),
    ('Prof. Nusrat Karim', 'nusrat.karim@gmail.com', 68000.00, 2),
    ('Dr. Mahmud Hasan', 'mahmud@gmail.com', 82000.00, 3),
    ('Md. Saiful Islam', 'saiful@gmail.com', 62000.00, 4),
    ('Farhana Akter', 'farhana@gmail.com', 58000.00, 5);

INSERT INTO courses (title, course_code, credit, dept_id, teach_id)
VALUES
    ('Introduction to Programming', 'CSE-101', 3.0, 1, 1),
    ('Electrical Circuit Analysis', 'EEE-201', 3.0, 2, 2),
    ('Principles of Management', 'BBA-101', 3.0, 3, 3),
    ('Engineering Mechanics', 'CE-101', 3.0, 4, 4),
    ('English Composition', 'ENG-101', 3.0, 5, 5);

INSERT INTO enrollments (std_id, course_id, enrollment_date, grade)
VALUES
    (1, 1, '2026-01-10', 'A+'),
    (2, 2, '2026-01-12', 'A'),
    (3, 3, '2026-01-15', 'A-'),
    (4, 4, '2026-01-18', 'B'),
    (5, 5, '2026-01-20', NULL);
```

</details>

<details>
<summary><b>Show data as tables</b></summary>

**Departments**

|  id | name                                | location   |
| --: | ----------------------------------- | ---------- |
|   1 | Computer Science & Engineering      | Building A |
|   2 | Electrical & Electronic Engineering | Building B |
|   3 | Business Administration             | Building C |
|   4 | Civil Engineering                   | Building D |
|   5 | English                             | Building E |

**Students**

|  id | name          | email            | phone       | dob        | dept_id |
| --: | ------------- | ---------------- | ----------- | ---------- | ------: |
|   1 | Rahim Ahmed   | rahim@gmail.com  | 01712345678 | 2003-05-12 |       1 |
|   2 | Karim Hasan   | karim@gmail.com  | 01812345678 | 2002-08-20 |       2 |
|   3 | Nusrat Jahan  | nusrat@gmail.com | 01912345678 | 2003-01-15 |       3 |
|   4 | Sakib Hossain | sakib@gmail.com  | 01612345678 | 2002-11-25 |       4 |
|   5 | Fatema Akter  | fatema@gmail.com | 01512345678 | 2003-07-10 |       5 |

**Teachers**

|  id | name               | email                  |   salary | dept_id |
| --: | ------------------ | ---------------------- | -------: | ------: |
|   1 | Dr. Arif Rahman    | arif@gmail.com         | 75000.00 |       1 |
|   2 | Prof. Nusrat Karim | nusrat.karim@gmail.com | 68000.00 |       2 |
|   3 | Dr. Mahmud Hasan   | mahmud@gmail.com       | 82000.00 |       3 |
|   4 | Md. Saiful Islam   | saiful@gmail.com       | 62000.00 |       4 |
|   5 | Farhana Akter      | farhana@gmail.com      | 58000.00 |       5 |

**Courses**

|  id | title                       | course_code | credit | dept_id | teach_id |
| --: | --------------------------- | ----------- | -----: | ------: | -------: |
|   1 | Introduction to Programming | CSE-101     |    3.0 |       1 |        1 |
|   2 | Electrical Circuit Analysis | EEE-201     |    3.0 |       2 |        2 |
|   3 | Principles of Management    | BBA-101     |    3.0 |       3 |        3 |
|   4 | Engineering Mechanics       | CE-101      |    3.0 |       4 |        4 |
|   5 | English Composition         | ENG-101     |    3.0 |       5 |        5 |

**Enrollments**

|  id | std_id | course_id | enrollment_date | grade |
| --: | -----: | --------: | --------------- | ----- |
|   1 |      1 |         1 | 2026-01-10      | A+    |
|   2 |      2 |         2 | 2026-01-12      | A     |
|   3 |      3 |         3 | 2026-01-15      | A-    |
|   4 |      4 |         4 | 2026-01-18      | B     |
|   5 |      5 |         5 | 2026-01-20      | NULL  |

</details>

---

## ALTER TABLE Practice

Each block undoes its own change, except where noted.

<details>
<summary><b>Columns: type, NOT NULL, default, rename, add and drop</b></summary>

```sql
-- Change type, then restore
ALTER TABLE students ALTER COLUMN phone TYPE VARCHAR(30);
ALTER TABLE students ALTER COLUMN phone TYPE VARCHAR(20);

-- NOT NULL: drop, then restore
ALTER TABLE students ALTER COLUMN phone DROP NOT NULL;
ALTER TABLE students ALTER COLUMN phone SET NOT NULL;

ALTER TABLE students ALTER COLUMN email DROP NOT NULL;
ALTER TABLE students ALTER COLUMN email SET NOT NULL;

-- Default value
ALTER TABLE students ALTER COLUMN phone SET DEFAULT 'N/A';
ALTER TABLE students ALTER COLUMN phone DROP DEFAULT;

-- Rename a column
ALTER TABLE students RENAME COLUMN phone TO contact_number;
ALTER TABLE students RENAME COLUMN contact_number TO phone;

-- Rename a table
ALTER TABLE students RENAME TO university_students;
ALTER TABLE university_students RENAME TO students;

-- Add and remove a column
ALTER TABLE students ADD COLUMN address VARCHAR(150);
ALTER TABLE students DROP COLUMN address;

-- Add multiple columns (these stay in the table)
ALTER TABLE students
    ADD COLUMN practice_age INT,
    ADD COLUMN practice_note TEXT;
```

</details>

<details>
<summary><b>Constraints: CHECK and UNIQUE</b></summary>

```sql
-- Name must have at least 3 characters
ALTER TABLE students
ADD CONSTRAINT name_length CHECK (LENGTH(name) >= 3);

-- To change a rule, drop it first and add it again
ALTER TABLE students DROP CONSTRAINT name_length;
ALTER TABLE students
ADD CONSTRAINT name_length CHECK (LENGTH(name) > 3);

ALTER TABLE students DROP CONSTRAINT name_length;
ALTER TABLE students
ADD CONSTRAINT name_length CHECK (LENGTH(name) >= 5);  -- stays

-- UNIQUE phone: add, rename, remove
ALTER TABLE students
ADD CONSTRAINT uq_students_phone UNIQUE (phone);

ALTER TABLE students
RENAME CONSTRAINT uq_students_phone TO unique_student_phone;

ALTER TABLE students
DROP CONSTRAINT unique_student_phone;
```

</details>

<details>
<summary><b>Database: rename, owner, timezone</b></summary>

```sql
-- You cannot rename the database you are connected to
\c postgres

ALTER DATABASE university_db RENAME TO unimanage_db;
ALTER DATABASE unimanage_db RENAME TO university_db;

-- The role must exist (skip CREATE ROLE if it already does)
CREATE ROLE admin;
ALTER DATABASE university_db OWNER TO admin;

-- Applies to new sessions
ALTER DATABASE university_db SET timezone TO 'Asia/Dhaka';

\c university_db
```

These commands need suitable PostgreSQL privileges. A rename also fails while other sessions are connected.

</details>

---

## Filtering

### SELECT, DISTINCT and aliases

```sql
SELECT title, course_code FROM courses;

SELECT DISTINCT location FROM departments;
SELECT DISTINCT credit FROM courses;
SELECT DISTINCT dept_id, credit FROM courses;

SELECT title AS course_title FROM courses;          -- column alias
SELECT c.title, c.course_code FROM courses AS c;    -- table alias
```

### WHERE

```sql
SELECT * FROM courses WHERE credit = 3;
SELECT * FROM courses WHERE credit != 3;
SELECT * FROM courses WHERE NOT credit = 3;
SELECT * FROM courses WHERE credit > 2 AND credit < 4;
SELECT * FROM courses WHERE credit = 3 OR dept_id = 2;
SELECT * FROM courses WHERE credit BETWEEN 2 AND 4;   -- includes 2 and 4
SELECT * FROM courses WHERE dept_id BETWEEN 4 AND 5;
```

### Pattern matching

| Operator | Case-sensitive | Example                       | Finds                           |
| -------- | -------------- | ----------------------------- | ------------------------------- |
| `LIKE`   | Yes            | `title LIKE 'E%'`             | Titles starting with `E`        |
| `ILIKE`  | No             | `title ILIKE '%engineering%'` | Titles containing "engineering" |

```sql
SELECT * FROM courses WHERE title LIKE 'E%';
SELECT * FROM courses WHERE title ILIKE '%engineering%';
```

---

## Sorting and Pagination

```sql
SELECT * FROM teachers ORDER BY salary DESC;              -- highest first
SELECT * FROM teachers ORDER BY salary ASC;               -- lowest first
SELECT * FROM teachers ORDER BY dept_id ASC, salary DESC;

SELECT * FROM teachers ORDER BY id LIMIT 3;               -- first 3
SELECT * FROM teachers ORDER BY id OFFSET 2;              -- skip 2
SELECT * FROM teachers ORDER BY id LIMIT 3 OFFSET 2;      -- rows 3 to 5
```

**Pagination formula:** `OFFSET = (page - 1) × page_size`

```sql
SELECT * FROM teachers ORDER BY id LIMIT 2 OFFSET 0;  -- page 1
SELECT * FROM teachers ORDER BY id LIMIT 2 OFFSET 2;  -- page 2
```

> [!TIP]
> Always use `ORDER BY` with `LIMIT` and `OFFSET`. Without it, row order is not guaranteed.

---

## JOINs

| JOIN         | Returns                      |
| ------------ | ---------------------------- |
| `INNER`      | Only matching rows           |
| `LEFT`       | All left rows, plus matches  |
| `RIGHT`      | All right rows, plus matches |
| `FULL OUTER` | All rows from both sides     |
| `CROSS`      | Every possible combination   |

> [!NOTE]
> Every sample row has a match, so `INNER`, `LEFT`, `RIGHT` and `FULL OUTER` give the same rows here. Add a department with no teacher to see the difference.

<details>
<summary><b>INNER JOIN</b></summary>

```sql
-- Teachers and departments
SELECT t.name AS "Teacher Name", d.name AS "Department Name"
FROM departments AS d
INNER JOIN teachers AS t ON d.id = t.dept_id;

-- Courses and teachers
SELECT c.title AS "Course_Title", t.name AS "Teacher_Name", c.credit AS "Course_Credit"
FROM courses AS c
INNER JOIN teachers AS t ON c.teach_id = t.id;

-- Enrollments and courses
SELECT e.std_id AS "Student_ID", c.title AS "Course Title", e.grade AS "Course Grade"
FROM enrollments AS e
INNER JOIN courses AS c ON e.course_id = c.id;

-- Three tables
SELECT s.name AS "Student_Name", c.title AS "Course_Title", e.grade AS "Grade"
FROM enrollments AS e
INNER JOIN students AS s ON e.std_id = s.id
INNER JOIN courses AS c ON e.course_id = c.id;
```

</details>

<details>
<summary><b>LEFT JOIN</b></summary>

```sql
-- Every department, with or without teachers
SELECT d.name AS "Department_Name", t.name AS "Teacher_Name"
FROM departments AS d
LEFT JOIN teachers AS t ON d.id = t.dept_id;

SELECT s.name AS "Student_Name", d.name AS "Department_Name"
FROM students AS s
LEFT JOIN departments AS d ON d.id = s.dept_id;

SELECT c.title AS "Course_Title", t.name AS "Teacher_Name", c.credit AS "Course_Credit"
FROM courses AS c
LEFT JOIN teachers AS t ON c.teach_id = t.id;

SELECT e.std_id AS "Student_ID", c.title AS "Course_Title", e.grade AS "Grade"
FROM enrollments AS e
LEFT JOIN courses AS c ON e.course_id = c.id;
```

</details>

<details>
<summary><b>RIGHT JOIN</b></summary>

```sql
-- Every teacher
SELECT d.name AS "Department_Name", t.name AS "Teacher_Name"
FROM departments AS d
RIGHT JOIN teachers AS t ON d.id = t.dept_id;

SELECT c.title AS "Course_Title", t.name AS "Teacher_Name", c.credit AS "Course_Credit"
FROM courses AS c
RIGHT JOIN teachers AS t ON c.teach_id = t.id;

SELECT e.std_id AS "Student_ID", c.title AS "Course_Title", e.grade AS "Grade"
FROM enrollments AS e
RIGHT JOIN courses AS c ON e.course_id = c.id;

SELECT s.name AS "Student_Name", e.course_id AS "Course_ID", e.grade AS "Grade"
FROM students AS s
RIGHT JOIN enrollments AS e ON s.id = e.std_id;
```

</details>

<details>
<summary><b>FULL OUTER JOIN</b></summary>

```sql
SELECT d.name AS "Department_Name", t.name AS "Teacher_Name"
FROM departments AS d
FULL OUTER JOIN teachers AS t ON d.id = t.dept_id;

SELECT s.name AS "Student_Name", e.course_id AS "Course_ID", e.grade AS "Grade"
FROM students AS s
FULL OUTER JOIN enrollments AS e ON s.id = e.std_id;
```

</details>

<details>
<summary><b>CROSS JOIN</b></summary>

Each query below returns 25 rows (5 × 5). `CROSS JOIN` has no `ON` condition. The first one is commented out in `queries.sql`.

```sql
SELECT d.name AS "Department_Name", t.name AS "Teacher_Name"
FROM departments AS d
CROSS JOIN teachers AS t;

SELECT s.name AS "Student_Name", c.title AS "Course_Title", c.credit AS "Course_Credit"
FROM students AS s
CROSS JOIN courses AS c;
```

</details>

---

## Notes

- **IDs:** `SERIAL` generates IDs automatically, but gaps can appear.
- **Timestamps:** `DEFAULT CURRENT_TIMESTAMP` fills values on insert. `updated_at` does **not** change on update unless you set it or add a trigger.
- **Credit type:** the ERD shows `smallint`, while the SQL uses `NUMERIC(3,1)` to allow values such as `3.0`.
- **Department consistency:** the schema does not require a course and its teacher to be in the same department.
- **ERD access:** the DrawSQL diagram is public to view, but editing needs permission.

---

## Roadmap

[`Making_Project.md`](./Making_Project.md) is the product requirements document for **UniManage**, a planned multi-tenant SaaS platform for public and private universities, starting in Bangladesh.

| Area          | Planned scope                                                                                                       |
| ------------- | ------------------------------------------------------------------------------------------------------------------- |
| **Access**    | Authentication, accounts, role-based access for administrators, registrars, department heads, teachers and students |
| **Academics** | Departments, courses, terms, offerings, enrollment approval and capacity                                            |
| **Records**   | Attendance, assessments, grade publishing, reports, notifications                                                   |
| **Platform**  | Shared PostgreSQL with tenant isolation, optional Row-Level Security                                                |
| **Quality**   | Security, performance, reliability, scalability, privacy, accessibility                                             |
| **Approach**  | MVP first, AI integration later                                                                                     |

> [!IMPORTANT]
> None of this is built yet. This repository has no application server, frontend, authentication, tenant tables, attendance tables, assessment tables or deployment setup.

---

## Project Files

| File                                       | Purpose                                  |
| ------------------------------------------ | ---------------------------------------- |
| [`queries.sql`](./queries.sql)             | Schema, sample data and practice queries |
| [`Making_Project.md`](./Making_Project.md) | UniManage requirements document          |
| [`readme.md`](./readme.md)                 | This documentation                       |

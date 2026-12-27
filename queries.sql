-- Create Table
create database university_db;

-- Create Department Table
create table
    if not exists departments (
        id serial primary key not null,
        name varchar(100) not null,
        location varchar(50) not null,
        created_at timestamp not null default CURRENT_TIMESTAMP,
        updated_at timestamp not null default CURRENT_TIMESTAMP
    );

-- Create Students Table
create table
    if not exists students (
        id serial primary key not null,
        name varchar(100) not null,
        email varchar(150) unique not null,
        phone varchar(20) not null,
        dob date not null,
        dept_id int references departments (id) not null,
        created_at timestamp not null default current_timestamp,
        updated_at timestamp not null default current_timestamp
    );

-- Create Teacher Table
create table
    if not exists teachers (
        id serial primary key not null,
        name varchar(100) not null,
        email varchar(150) unique not null,
        salary numeric(10, 2) check (salary >= 0) not null,
        dept_id int references departments (id) not null,
        created_at timestamp not null default current_timestamp,
        updated_at timestamp not null default current_timestamp
    );

-- Create Courses Table
create table
    if not exists courses (
        id serial primary key not null,
        title varchar(150) unique not null,
        course_code varchar(20) unique not null,
        credit numeric(3, 1) check (credit > 0) not null,
        dept_id int references departments (id) not null,
        teach_id int references teachers (id) not null,
        created_at timestamp not null default current_timestamp,
        updated_at timestamp not null default current_timestamp
    );

-- Create Enrollment Table
create table
    if not exists enrollments (
        id serial primary key not null,
        std_id int references students (id) not null,
        course_id int references courses (id) not null,
        enrollment_date date not null,
        grade varchar(2) check (grade in ('A', 'A+', 'A-', 'B', 'C', 'D', 'F')),
        created_at timestamp not null default current_timestamp,
        updated_at timestamp not null default current_timestamp,
        unique (std_id, course_id)
    );

-- Insert Data into departments
insert into
    departments (name, location)
values
    ('Computer Science & Engineering', 'Building A'),
    (
        'Electrical & Electronic Engineering',
        'Building B'
    ),
    ('Business Administration', 'Building C'),
    ('Civil Engineering', 'Building D'),
    ('English', 'Building E');

-- Retrieve All Data
select
    *
from
    departments;

-- Insert Data into Students
insert into
    students (name, email, phone, dob, dept_id)
values
    (
        'Rahim Ahmed',
        'rahim@gmail.com',
        '01712345678',
        '2003-05-12',
        1
    ),
    (
        'Karim Hasan',
        'karim@gmail.com',
        '01812345678',
        '2002-08-20',
        2
    ),
    (
        'Nusrat Jahan',
        'nusrat@gmail.com',
        '01912345678',
        '2003-01-15',
        3
    ),
    (
        'Sakib Hossain',
        'sakib@gmail.com',
        '01612345678',
        '2002-11-25',
        4
    ),
    (
        'Fatema Akter',
        'fatema@gmail.com',
        '01512345678',
        '2003-07-10',
        5
    );

-- Retrieve all data
select
    *
from
    students;

-- insert data into teachers
insert into
    teachers (name, email, salary, dept_id)
values
    ('Dr. Arif Rahman', 'arif@gmail.com', 75000.00, 1),
    (
        'Prof. Nusrat Karim',
        'nusrat.karim@gmail.com',
        68000.00,
        2
    ),
    (
        'Dr. Mahmud Hasan',
        'mahmud@gmail.com',
        82000.00,
        3
    ),
    (
        'Md. Saiful Islam',
        'saiful@gmail.com',
        62000.00,
        4
    ),
    ('Farhana Akter', 'farhana@gmail.com', 58000.00, 5);

-- Get All Retrieve data from teachers
select
    *
from
    teachers;

-- insert data into course
insert into
    courses (title, course_code, credit, dept_id, teach_id)
values
    (
        'Introduction to Programming',
        'CSE-101',
        3.0,
        1,
        1
    ),
    (
        'Electrical Circuit Analysis',
        'EEE-201',
        3.0,
        2,
        2
    ),
    ('Principles of Management', 'BBA-101', 3.0, 3, 3),
    ('Engineering Mechanics', 'CE-101', 3.0, 4, 4),
    ('English Composition', 'ENG-101', 3.0, 5, 5);

-- Get all data from courses
select
    *
from
    courses;

-- insert data into enrollments
insert into
    enrollments (std_id, course_id, enrollment_date, grade)
values
    (1, 1, '2026-01-10', 'A+'),
    (2, 2, '2026-01-12', 'A'),
    (3, 3, '2026-01-15', 'A-'),
    (4, 4, '2026-01-18', 'B'),
    (5, 5, '2026-01-20', NULL);

-- Retrieved Data From enrollments
select
    *
from
    enrollments;

-- Alter Practice

-- Practice Task 1
-- তোমার existing students table-এ:
-- - Column: phone
-- - Current type: VARCHAR(20)
-- - New type: VARCHAR(25)

alter table students
  alter column phone type varchar(30);

alter table students
  alter column phone type varchar(20);

-- Practice Task 2:
-- তোমার students table-এর phone column-এ NOT NULL constraint যোগ করার SQL query লেখো।
  
alter table students
  alter column phone set not null;



-- Practice Task 3:
-- এবার students.phone column থেকে NOT NULL constraint remove করার query লেখো।

alter table students
  alter column phone drop not null;



-- Practice Task 4:
-- students table-এর phone column-এর নাম পরিবর্তন করে contact_number করো।

alter table students
  rename column phone to contact_number;

-- Practice Task 5:
-- তোমার students table-এর নাম পরিবর্তন করে university_students করো।

alter table students
  rename to university_students;

alter table university_students
  rename to students;

Practice Task 6:

তোমার existing students table-এ একটি নতুন column যোগ করো:
- Column name: address
- Data type: VARCHAR(150)
- Constraint: NULL allowed

 alter table students
  add column address varchar(150);

-- Practice Task 7:

-- এবার students table থেকে address column-টি remove করার query লেখো।

alter table students
  drop column address;

-- Practice Task 8:

-- তোমার students table-এর phone column-এর default value হিসেবে 'N/A' সেট করো।

alter table students
  alter column phone set default 'N/A';

alter table students
  rename column contact_number to phone;

-- Practice Task 9:

-- এবার students.phone column থেকে default value 'N/A' remove করো।

alter table students
  alter column phone drop default;

-- Practice Task 10:

-- email column থেকে NOT NULL constraint remove করার query লেখো।

alter table students
  alter column email drop not null;

alter table students
  alter column email set not null;


-- তোমার students table-এর name column-এ একটি CHECK constraint যোগ করো, 
-- যেন name-এর length কমপক্ষে 3 characters হয়।

alter table students
  add constraint name_length
  check(length(name)>=3);


-- Practice Task 11: ADD CONSTRAINT
-- Problem: students table-এর name column-এ name_length নামে CHECK constraint যোগ করো, যেন name-এর length 3-এর বেশি হয়।


ALTER TABLE students
ADD CONSTRAINT name_length
CHECK (LENGTH(name) > 3);

-- Practice Task 12: DROP CONSTRAINT
-- Problem: students table থেকে name_length constraint remove করো।

ALTER TABLE students
DROP CONSTRAINT name_length;

-- Practice Task 13: ADD Multiple Columns
-- Problem: students table-এ একসঙ্গে দুটি column যোগ করো:
-- - practice_age — INT
-- - practice_note — TEXT

ALTER TABLE students
ADD COLUMN practice_age INT,
ADD COLUMN practice_note TEXT;


-- Practice Task 15
-- তোমার students table-এর phone column-এর ওপর uq_students_phone নামে একটি UNIQUE constraint যোগ করো।

alter table students
  add constraint uq_students_phone unique(phone);

alter table students
  drop constraint uq_students_phone;

-- Practice Task 16: RENAME CONSTRAINT
-- Problem: uq_students_phone constraint-এর নাম পরিবর্তন করে unique_student_phone করো।

alter table students
  rename constraint uq_students_phone to unique_student_phone;

-- Practice Task 17: Replace Constraint
-- Problem: তোমার students table-এর name_length constraint-এর condition পরিবর্তন করতে হবে:
-- - Existing condition: LENGTH(name) > 3
-- - New condition: LENGTH(name) >= 5

alter table students
  add constraint name_length
  check(length(name)>3);

alter table students
  drop constraint name_length;

alter table students
  add constraint name_length
  check(length(name)>=5);

-- Practice Task 19:

-- ধরো তুমি university_db-এর নাম পরিবর্তন করে unimanage_db করতে চাও।

alter database university_db
  rename to unimanage_db;

alter database unimanage_db
  rename to university_db;

-- Practice Task 20:
-- ধরো university_db database-এর owner পরিবর্তন করে admin করতে চাও।

alter database university_db
  owner to admin; 

-- Practice Task 21:
-- university_db database-এর default timezone Asia/Dhaka সেট করার SQL query লেখো।

alter database university_db
  set timezone to 'Asia/Dhaka';


-- Here Select,Where,distinct,Column Alias,And,Or,Not,Between,Ilike,Like,


-- Module 74 — Practice Task 1
-- courses table থেকে শুধু title এবং course_code column দেখানোর SQL query লেখো।

select title,course_code from courses;

-- Practice Task 2 — DISTINCT
-- departments table থেকে প্রতিটি আলাদা location দেখানোর query লেখো।

select distinct credit from courses;

-- Practice Task 3 — DISTINCT with Multiple Columns
-- courses table থেকে প্রতিটি unique dept_id এবং credit combination দেখানোর query লেখো।

select distinct dept_id,credit from courses;

-- Practice Task 4 — Column Alias
-- courses table থেকে title column দেখাও, কিন্তু result-এ column-এর নাম course_title দেখাবে।

select title as "course_title" from courses;

-- Practice Task 5 — Table Alias
-- courses table-কে c নামে alias দিয়ে শুধু title এবং course_code select করো।

select title,course_code from courses as "c";

-- Practice Task 6

-- courses table থেকে যেসব course-এর credit 3, সেগুলোর সব column দেখানোর query লেখো।

select * from courses
where credit = 3;

-- Practice Task 7
-- courses table থেকে যেসব course-এর credit 3 নয়, সেগুলোর সব column দেখাও।

select * from courses
  where credit != 3;

-- Practice Task 8
-- courses table থেকে যেসব course-এর credit 2-এর বেশি এবং 4-এর কম, সেগুলোর সব column দেখাও।

select * from courses
  where credit > 2 and credit < 4;

-- Practice Task 9
-- courses table থেকে যেসব course-এর credit 3 অথবা dept_id 2, সেগুলোর সব column দেখাও।

select * from courses
  where credit = 3 or dept_id = 2;

-- Practice Task 10 — NOT
-- courses table থেকে যেসব course-এর credit 3 নয়, সেগুলোর সব column দেখাও।

select * from courses
  where not credit = 3;

-- Practice Task 11 — BETWEEN
-- courses table থেকে যেসব course-এর credit 2 থেকে 4-এর মধ্যে (দুই প্রান্তসহ), সেগুলোর সব column দেখাও।


select * from courses
  where credit between 2 and 4;

select * from courses
  where dept_id between 4 and 5;

-- Practice Task 12 — LIKE
-- courses table থেকে যেসব course-এর title letter D দিয়ে শুরু হয়, সেগুলোর সব column দেখাও।

select * from courses
  where title like 'D%';

-- Practice Task 13 — ILIKE
-- courses table থেকে যেসব course-এর title-এ database শব্দটি আছে, uppercase/lowercase উপেক্ষা করে সেগুলোর সব column দেখাও।

select * from courses
  where title ilike 'database';

-- Teacher Query

-- Practice Task 14
-- teachers table-এর সব teacher-কে salary অনুযায়ী বড় থেকে ছোট সাজিয়ে দেখানোর SQL query লেখো।

select * from teachers
  order by salary  desc;

-- Order By,Offset,Limit,Pagination,Sorting

-- তবে Practice Task 15-এ ASC চেয়েছিলাম, তুমি আবার DESC দিয়েছ।
select * from teachers
  order by salary asc;


-- Practice Task 16 — Multiple Column Sorting
-- teachers table-এর data প্রথমে dept_id অনুযায়ী ছোট থেকে বড় এবং একই department-এর মধ্যে salary অনুযায়ী বড় থেকে ছোট সাজাও।

select * from teachers
  order by dept_id asc,salary desc;

-- Practice Task 17 — LIMIT
-- এবার teachers table-এর প্রথম 3টি row দেখাও।

select * from teachers
  limit 3;

--   Practice Task 18 — OFFSET
-- teachers table থেকে প্রথম 2টি row বাদ দিয়ে বাকি row দেখাও।

select * from teachers
  offset 2;

-- Practice Task 19 — LIMIT + OFFSET
-- teachers table থেকে প্রথম 2টি row বাদ দিয়ে পরের 3টি row দেখাও।

select * from teachers
  limit 3 offset 2;

-- Practice Task 1 — INNER JOIN
-- teachers এবং departments table JOIN করে নিচের column দেখাও:
-- - teachers.name
-- - departments.name

select t.name as "Teacher Name",d.name as "Department Name" from departments as "d"
  inner join teachers as "t" on d.id = t.dept_id;


-- Practice Task 2 — INNER JOIN
-- এবার courses এবং teachers table JOIN করো।

-- Result-এ নিচের column দেখাবে:
-- 1. courses.title
-- 2. teachers.name
-- 3. courses.credit

select c.title as "Courrse_Title",t.name as "Teacher_Name",c.credit as "Course_Credit" from courses as "c"
  inner join teachers as "t" on c.teach_id = t.id;

-- Practice Task 3 — INNER JOIN
-- এবার enrollments এবং courses table JOIN করো।

-- Result-এ দেখাবে:
-- 1. enrollments.std_id
-- 2. courses.title
-- 3. enrollments.grade

select e.std_id as "Student_ID",c.title as "Course Title",e.grade as "Course Grade" from enrollments as "e"
  inner join courses as "c" on e.course_id = c.id;


-- Practice Task 4 — INNER JOIN (Three Tables)
-- এবার তিনটি table JOIN করো:
-- - enrollments
-- - students
-- - courses
-- Result-এ দেখাবে:
-- 1. students.name
-- 2. courses.title
-- 3. enrollments.grade

select s.name as "Student_Name",c.title as "Course_Title",e.grade as "Grade" from enrollments as "e"
  inner join students as "s" on e.std_id = s.id
  inner join courses as "c" on e.course_id = c.id;


-- Tables: departments and teachers

-- Your task: Write a query to display:
-- 1. departments.name → Department_Name
-- 2. teachers.name → Teacher_Name
-- Requirements:
-- - Use LEFT JOIN.
-- - departments must be the left table.
-- - teachers must be the right table.
-- - Show all departments, even if they have no teachers.
-- - Use table aliases.


 select d.name as "Department_Name",t.name as "Teacher_Name"  from departments as "d"
   left join teachers as "t" on d.id = t.dept_id;

-- LEFT JOIN — Practice Task 2
-- students এবং departments table ব্যবহার করো।

-- Display:
-- 1. students.name → Student_Name
-- 2. departments.name → Department_Name
-- Requirements:
-- - সব students দেখাতে হবে।
-- - Department না থাকলেও student যেন বাদ না যায়।
-- - Use LEFT JOIN and table aliases.

select s.name as "Student_Name",d.name as "Department_Name" from students as "s"
  left join departments as "d" on d.id = s.dept_id;

-- LEFT JOIN — Practice Task 3
-- courses এবং teachers table ব্যবহার করো।

-- Display:
-- 1. courses.title → Course_Title
-- 2. teachers.name → Teacher_Name
-- 3. courses.credit → Course_Credit
-- Requirements:
-- - সব courses দেখাতে হবে।
-- - কোনো course-এর teacher না থাকলেও course যেন বাদ না যায়।
-- - Use LEFT JOIN and table aliases.

select c.title as "Course_Title",t.name as "Teacher_Name",c.credit as "Course_Credit" from courses as "c"
  left join teachers as "t" on c.teach_id = t.id;


-- LEFT JOIN — Practice Task 4
-- enrollments এবং courses table ব্যবহার করো।

-- Display:
-- 1. enrollments.std_id → Student_ID
-- 2. courses.title → Course_Title
-- 3. enrollments.grade → Grade
-- Requirements:
-- - সব enrollments দেখাতে হবে।
-- - Course matching না থাকলেও enrollment যেন বাদ না যায়।
-- - Use LEFT JOIN and table aliases.


select e.std_id as "Student_ID",c.title as "Course_Title",e.grade as "Grade" from enrollments as "e"
  left join courses as "c" on e.course_id = c.id;

-- Practice Task 1

-- Use these tables:
-- - departments
-- - teachers
-- Display:
-- 1. departments.name → Department_Name
-- 2. teachers.name → Teacher_Name
-- Requirements:
-- - Use RIGHT JOIN.
-- - departments হবে LEFT table।
-- - teachers হবে RIGHT table।
-- - সব teachers দেখাতে হবে, department matching না থাকলেও।
-- - Use table aliases.

select d.name as "Department_Name",t.name as "Teacher_Name" from departments as "d"
  right join teachers as "t" on d.id = t.dept_id;

-- RIGHT JOIN — Practice Task 2
-- Use courses and teachers tables.

-- Display:
-- 1. courses.title → Course_Title
-- 2. teachers.name → Teacher_Name
-- 3. courses.credit → Course_Credit
-- Requirements:
-- - Use RIGHT JOIN.
-- - courses হবে LEFT table।
-- - teachers হবে RIGHT table।
-- - সব teachers দেখাতে হবে, course matching না থাকলেও।
-- - Use table aliases.

select c.title as "Course_Title",t.name as "Teacher_Name",c.credit as "Course_Credit" from courses as "c"
  right join teachers as "t" on c.teach_id = t.id;


-- RIGHT JOIN — Practice Task 3
-- Use enrollments and courses tables.

-- Display:
-- 1. enrollments.std_id → Student_ID
-- 2. courses.title → Course_Title
-- 3. enrollments.grade → Grade
-- Requirements:
-- - Use RIGHT JOIN.
-- - enrollments হবে LEFT table।
-- - courses হবে RIGHT table।
-- - সব courses দেখাতে হবে, enrollment না থাকলেও।
-- - Use table aliases.

select e.std_id as "Student_ID",c.title as "Course_Title",e.grade as "Grade" from enrollments as "e"
  right join courses as "c" on e.course_id = c.id;


-- RIGHT JOIN — Practice Task 4
-- Use students and enrollments tables.

-- Display:
-- 1. students.name → Student_Name
-- 2. enrollments.course_id → Course_ID
-- 3. enrollments.grade → Grade
-- Requirements:
-- - Use RIGHT JOIN.
-- - students হবে LEFT table।
-- - enrollments হবে RIGHT table।
-- - সব enrollments দেখাতে হবে।
-- - Use table aliases.


-- Retrive All Data
select
  s.name as "Student_Name",
  e.course_id as "Course_ID",
  e.grade as "Grade"
from
  students as "s"
  right join enrollments as "e" on s.id = e.std_id;



-- Practice Task 1 — FULL OUTER JOIN
-- Tables: departments and teachers

-- Display:
-- 1. departments.name → Department_Name
-- 2. teachers.name → Teacher_Name
-- Requirements:
-- - Use FULL OUTER JOIN.
-- - Use table aliases.
-- - Show all departments and all teachers, including unmatched rows.

select d.name as "Department_Name",t.name as "Teacher_Name"  from departments as "d"
full outer join teachers as "t" on d.id = t.dept_id;

-- FULL OUTER JOIN — Practice Task 2
-- Tables: students and enrollments

-- Display:
-- 1. students.name → Student_Name
-- 2. enrollments.course_id → Course_ID
-- 3. enrollments.grade → Grade
-- Requirements:
-- - Use FULL OUTER JOIN.
-- - students LEFT table হবে।
-- - enrollments RIGHT table হবে।
-- - সব students এবং সব enrollments দেখাতে হবে।
-- - Use table aliases.


select s.name as "Student_Name",e.course_id as "Course_ID",e.grade as "Grade" from students as "s"
full outer join enrollments as  "e" on s.id = e.std_id;



-- Practice Task 1 — CROSS JOIN
-- Tables: departments and teachers

-- Display:
-- 1. departments.name → Department_Name
-- 2. teachers.name → Teacher_Name
-- Requirements:
-- - Use CROSS JOIN.
-- - Use table aliases.
-- - No ON condition.

-- select d.name as "Department_Name",t.name as "Teacher_Name" from departments as "d"
-- cross join teachers as "t";

-- CROSS JOIN — Practice Task 2 (Final)
-- Tables: students and courses

-- Display:
-- 1. students.name → Student_Name
-- 2. courses.title → Course_Title
-- 3. courses.credit → Course_Credit
-- Requirements:
-- - Use CROSS JOIN.
-- - Use table aliases.
-- - No ON condition.

select s.name as "Student_Name",c.title as "Course_Title",c.credit as "Course_Credit" from students as "s"
cross join courses as "c";
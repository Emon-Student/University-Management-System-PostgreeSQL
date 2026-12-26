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
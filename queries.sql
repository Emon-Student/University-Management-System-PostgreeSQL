-- Create Table
create database university_db;
-- Create Department Table
create table if not exists departments(
  id serial primary key not null,
  name varchar(100) not null,
  location varchar(50) not null,
  created_at timestamp not null default CURRENT_TIMESTAMP,
  updated_at timestamp not null default CURRENT_TIMESTAMP
);
-- Create Students Table
create table if not exists students(
  id serial primary key not null,
  name varchar(100) not null,
  email varchar(150) unique not null,
  phone varchar(20) not null,
  dob date not null,
  dept_id int references departments(id) not null,
  created_at timestamp not null default current_timestamp,
  updated_at timestamp not null default current_timestamp
);
-- Create Teacher Table
create table if not exists teachers(
  id serial primary key not null,
  name varchar(100) not null,
  email varchar(150) unique not null,
  salary numeric(10,2) check(salary>=0) not null,
  dept_id int references departments(id) not null,
  created_at timestamp not null default current_timestamp,
  updated_at timestamp not null default current_timestamp
);
-- Create Courses Table
create table if not exists courses(
  id serial primary key not null,
  title varchar(150) unique not null,
  course_code varchar(20) unique not null,
  credit numeric(3,1) check(credit>0) not null,
  dept_id int references departments(id) not null,
  teach_id int references teachers(id) not null,
  created_at timestamp not null default current_timestamp,
  updated_at timestamp not null default current_timestamp
);
-- Create Enrollment Table
create table if not exists enrollments(
  id serial primary key not null,
  std_id int references students(id) not null,
  course_id int references courses(id) not null,
  enrollment_date date not null,
  grade varchar(2) check(grade in('A','A+','A-','B','C','D','F')),
  created_at timestamp not null default current_timestamp, 
  updated_at timestamp not null default current_timestamp,
  unique(std_id,course_id)
);














University Management System – Sample Dataset

1. Departments
   Table: departments
   id name location
   1 Computer Science & Engineering Building A
   2 Electrical & Electronic Engineering Building B
   3 Business Administration Building C
   4 Civil Engineering Building D
   5 English Building E
2. Students
   Table: students
   id name email phone dob dept_id
   1 Rahim Ahmed rahim@gmail.com 01712345678 2003-05-12 1
   2 Karim Hasan karim@gmail.com 01812345678 2002-08-20 2
   3 Nusrat Jahan nusrat@gmail.com 01912345678 2003-01-15 3
   4 Sakib Hossain sakib@gmail.com 01612345678 2002-11-25 4
   5 Fatema Akter fatema@gmail.com 01512345678 2003-07-10 5
3. Teachers
   Table: teachers
   id name email salary dept_id
   1 Dr. Arif Rahman arif@gmail.com 75000.00 1
   2 Prof. Nusrat Karim nusrat.karim@gmail.com 68000.00 2
   3 Dr. Mahmud Hasan mahmud@gmail.com 82000.00 3
   4 Md. Saiful Islam saiful@gmail.com 62000.00 4
   5 Farhana Akter farhana@gmail.com 58000.00 5
4. Courses
   Table: courses
   id title course_code credit dept_id teach_id
   1 Introduction to Programming CSE-101 3.0 1 1
   2 Electrical Circuit Analysis EEE-201 3.0 2 2
   3 Principles of Management BBA-101 3.0 3 3
   4 Engineering Mechanics CE-101 3.0 4 4
   5 English Composition ENG-101 3.0 5 5
5. Enrollments
   Table: enrollments
   id std_id course_id enrollment_date grade
   1 1 1 2026-01-10 A+
   2 2 2 2026-01-12 A
   3 3 3 2026-01-15 A-
   4 4 4 2026-01-18 B
   5 5 5 2026-01-20 NULL
   Database summary
   5
   Tables created

25
Total records inserted

Table Records
Departments 5
Students 5
Teachers 5
Courses 5
Enrollments 5
Total 25
Initial database setup complete

Important: created_at এবং updated_at আমরা INSERT করার সময় দিইনি। PostgreSQL-এর DEFAULT CURRENT_TIMESTAMP থেকে automatically value তৈরি হয়েছে।




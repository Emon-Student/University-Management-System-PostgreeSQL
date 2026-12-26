# UniManage

## Product Requirements Document (PRD)

**Document version:** 1.0  
**Product status:** Planning & Requirements  
**Product type:** Multi-Tenant SaaS Web Application  
**Target market:** Public and Private Universities  
**Initial market focus:** Bangladesh  
**Business direction:** Portfolio project → Product validation → Potential SaaS business  
**Development approach:** MVP-first, iterative development  
**AI integration:** Future phase

---

# 1. Product Overview

## 1.1 Product description

UniManage is a multi-tenant university academic management platform designed to centralize academic operations for universities.

It provides separate, secure workspaces for universities, allowing administrators, registrar staff, department heads, teachers, and students to manage academic activities through one integrated platform.

Each university can configure its own academic structure, policies, users, courses, semesters, and grading rules.

## 1.2 Product vision

Build a reliable, secure, configurable, and user-friendly academic management platform that simplifies university operations and improves academic data management.

## 1.3 Product mission

Help universities reduce manual administrative work, improve academic record accuracy, simplify student services, and make academic information accessible to authorized users.

## 1.4 Core value proposition

- Centralized academic records.
- Reduced manual administrative workload.
- More organized student and teacher management.
- Simplified course registration and enrollment.
- Reliable attendance and grading records.
- Better academic reporting.
- Secure access to institutional information.
- Configurable workflows for different universities.

---

# 2. Problem Statement

Universities manage large amounts of academic information.

Examples include:

- Student profiles.
- Teacher records.
- Departments.
- Courses.
- Academic semesters.
- Course registrations.
- Attendance.
- Assessments.
- Grades and results.

When these activities depend on disconnected tools, spreadsheets, paper forms, or manual processes, several problems can arise.

| Problem                       | Impact                                       |
| ----------------------------- | -------------------------------------------- |
| Disconnected academic records | Difficult to maintain consistent information |
| Manual enrollment             | More administrative workload                 |
| Duplicate records             | Data inconsistency                           |
| Manual attendance             | Time-consuming tracking                      |
| Spreadsheet-based grading     | Increased risk of errors                     |
| Limited reporting             | Difficult academic analysis                  |
| Poor access management        | Unauthorized data access                     |
| Multiple disconnected systems | Repeated data entry                          |

## Problem statement

Universities need a centralized platform that organizes academic information, supports their institutional workflows, and provides secure access to the right information for each user.

UniManage aims to address these problems through a unified academic management platform.

---

# 3. Target Market

## 3.1 Primary target customers

Public and private universities.

Initial geographic focus: Bangladesh.

## 3.2 Target institution characteristics

- Small and medium-sized universities as initial validation targets.
- Institutions with multiple academic departments.
- Universities managing multiple semesters or academic terms.
- Institutions looking to improve digital academic administration.

These are initial target segments, not confirmed market-size claims.

## 3.3 Different institutional requirements

| Area              | Public universities              | Private universities            |
| ----------------- | -------------------------------- | ------------------------------- |
| Academic calendar | Institution-specific             | Institution-specific            |
| Semester system   | Semester or annual               | Often trimester or semester     |
| Grading           | Institution-specific             | Institution-specific            |
| Enrollment        | May involve centralized approval | May involve online registration |
| Departments       | Multiple                         | Multiple                        |
| Academic policies | Institution-specific             | Institution-specific            |

**Product requirement:** UniManage must support configurable academic policies instead of hardcoding one university's rules.

---

# 4. Product Model — Multi-Tenant SaaS

## 4.1 What is multi-tenancy?

Multi-tenancy means multiple universities use the same application platform while keeping their institutional data isolated.

Example:

- University A uses UniManage.
- University B uses UniManage.
- University C uses UniManage.

Each university has its own:

- Students.
- Teachers.
- Departments.
- Courses.
- Academic records.
- Configurations.
- Users and permissions.

A user from University A must never access University B's private academic data.

## 4.2 Proposed architecture

**Initial database strategy:** Shared PostgreSQL database with shared tables and tenant identifiers.

Every tenant-owned record will be associated with a `tenant_id`.

Example:

| tenant_id | student_id | student_name |
| --------- | ---------: | ------------ |
| UNI001    |        101 | Emon         |
| UNI001    |        102 | Rahim        |
| UNI002    |        101 | Karim        |

The same student ID may exist in different universities because identifiers are tenant-scoped.

## 4.3 Tenant isolation requirements

- Every university has a unique tenant identity.
- Tenant-owned records must belong to one tenant.
- All tenant-specific API operations must enforce tenant access.
- Users cannot switch tenants without authorization.
- Database relationships must prevent cross-tenant references.
- Tenant isolation must be tested at the API and database levels.
- Platform-level administrators must have explicitly controlled cross-tenant access.

**Architecture decision:** Use application-level tenant authorization and evaluate PostgreSQL Row-Level Security (RLS) as an additional database protection layer.

---

# 5. User Personas

## Persona 1 — Platform Super Administrator

**Role:** UniManage platform operator.

**Goals:**

- Register universities.
- Manage tenant accounts.
- Activate or suspend institutions.
- Monitor platform health.
- Manage platform-wide configurations.

**Permissions:**

- Manage tenant lifecycle.
- Access platform-level reports.
- Manage platform configurations.

**Restrictions:**

- Ordinary platform operations should not expose university academic records unnecessarily.

## Persona 2 — University Administrator

**Role:** Institution-level administrator.

**Goals:**

- Configure the university.
- Manage departments.
- Manage academic years and semesters.
- Manage teachers and students.
- Manage courses and academic operations.

**Permissions:**

- Manage institution-level data.
- Assign institutional roles.
- Configure academic policies.
- Access institutional reports.

## Persona 3 — Registrar / Academic Office Staff

**Role:** Academic operations manager.

**Goals:**

- Maintain academic records.
- Manage enrollment processes.
- Verify student information.
- Manage academic progression.
- Generate official reports.

**Permissions:**

- Manage assigned academic operations.
- Review enrollment requests.
- Access authorized academic records.

## Persona 4 — Department Head

**Role:** Department-level academic manager.

**Goals:**

- Monitor department activities.
- Review course offerings.
- Manage teacher assignments.
- Monitor department students.
- Review academic performance.

**Permissions:**

- Access assigned department information.
- Manage permitted departmental activities.
- Review department reports.

## Persona 5 — Teacher

**Role:** Academic instructor.

**Goals:**

- View assigned courses.
- View enrolled students.
- Manage attendance.
- Record assessments.
- Submit grades.

**Permissions:**

- Access assigned courses.
- Manage permitted attendance and assessment records.
- View relevant student information.

## Persona 6 — Student

**Role:** University learner.

**Goals:**

- Access academic information.
- Register for courses.
- View schedules.
- Check attendance.
- View results.

**Permissions:**

- Access own academic profile.
- View eligible courses.
- Submit enrollment requests.
- View own academic records.

---

# 6. Role-Based Access Control (RBAC)

| Feature                    | Super Admin | University Admin     | Registrar            | Department Head | Teacher         | Student        |
| -------------------------- | ----------- | -------------------- | -------------------- | --------------- | --------------- | -------------- |
| Manage tenants             | Yes         | No                   | No                   | No              | No              | No             |
| Manage university settings | No          | Yes                  | Limited              | No              | No              | No             |
| Manage departments         | No          | Yes                  | Limited              | Limited         | No              | No             |
| Manage students            | No          | Yes                  | Yes                  | Limited         | View assigned   | Own profile    |
| Manage teachers            | No          | Yes                  | Limited              | Assigned dept.  | Own profile     | No             |
| Manage courses             | No          | Yes                  | Limited              | Assigned dept.  | View assigned   | View available |
| Manage enrollment          | No          | Yes                  | Yes                  | Review          | View assigned   | Request        |
| Attendance                 | No          | View                 | View                 | View dept.      | Manage assigned | View own       |
| Grades                     | No          | Authorized oversight | Authorized oversight | Review          | Submit assigned | View own       |
| Reports                    | Platform    | Institution          | Academic             | Department      | Assigned        | Own            |

**Important:** This table defines the initial permission direction. Detailed permissions and approval boundaries will be finalized during authorization design.

---

# 7. Functional Requirements

Functional requirements describe what the system must do.

## FR-01: Authentication and Account Management

The system must support:

- User registration through authorized institutional processes.
- Login and logout.
- Password hashing.
- Password reset.
- Account activation and deactivation.
- Role-based authorization.
- Session management.
- Secure access to protected resources.

Acceptance requirements:

- Invalid credentials must not authenticate.
- Inactive users must not access protected features.
- Users must only access authorized resources.
- Passwords must never be stored in plain text.

## FR-02: Tenant Management

The system must support:

- Creating university tenants.
- Updating institutional information.
- Activating and suspending tenants.
- Assigning the first university administrator.
- Tenant-specific configurations.

Acceptance requirements:

- Every university receives a unique tenant identifier.
- Tenant data must remain isolated.
- Suspended tenants cannot perform normal academic operations.

## FR-03: Department Management

The system must support:

- Create department.
- View departments.
- Update department.
- Deactivate department.
- Assign department heads.

Acceptance requirements:

- Department names must be unique within a university according to its naming policy.
- Departments cannot be deleted when dependent records exist without an approved archival process.

## FR-04: Student Management

The system must support:

- Student registration.
- Student profile management.
- Student ID management.
- Department assignment.
- Academic status management.
- Student search and filtering.

Acceptance requirements:

- Student identifiers must be unique within the tenant.
- Required student information must be validated.
- Student records must belong to the correct university.

## FR-05: Teacher Management

The system must support:

- Teacher registration.
- Teacher profile management.
- Department assignment.
- Teacher status management.
- Teacher course assignment visibility.

Acceptance requirements:

- Teacher identifiers must be unique within the tenant.
- Teachers must only access assigned academic information.

## FR-06: Academic Structure Management

The system must support:

- Academic years.
- Semesters or academic terms.
- Departments.
- Programs or academic tracks where applicable.
- Courses.
- Course offerings.
- Class sections.
- Teacher assignments.

Acceptance requirements:

- Each academic offering must belong to the correct institution and academic term.
- A course can be offered in multiple terms.
- Different offerings can have different teachers and sections.

## FR-07: Course Enrollment

The system must support:

- Viewing available course offerings.
- Submitting enrollment requests.
- Approving or rejecting requests where required.
- Checking available seats.
- Preventing duplicate enrollment.
- Viewing enrollment history.
- Cancelling enrollment according to institutional policy.

Acceptance requirements:

- A student cannot enroll in the same offering twice.
- Enrollment must respect capacity.
- Enrollment must respect configured eligibility rules.
- Concurrent enrollment requests must not exceed available capacity.
- Unauthorized users cannot approve enrollments.

## FR-08: Attendance Management

The system must support:

- Creating attendance sessions.
- Marking student attendance.
- Updating attendance within authorized rules.
- Viewing attendance history.
- Generating attendance reports.

Acceptance requirements:

- Only authorized teachers or staff can record attendance.
- Attendance must belong to the correct course offering and student.
- Duplicate attendance records for the same session and student must be prevented.

## FR-09: Assessment and Grade Management

The system must support:

- Creating assessments.
- Defining assessment types and marks.
- Recording student scores.
- Calculating results according to configured rules.
- Publishing grades.
- Viewing academic results.

Acceptance requirements:

- Assessment marks must respect maximum marks.
- Only authorized users can submit or publish grades.
- Published results must have controlled modification rules.
- Grade calculations must follow the institution's configured grading policy.

## FR-10: Academic Reporting

The system must support:

- Student reports.
- Course enrollment reports.
- Attendance reports.
- Teacher assignment reports.
- Department reports.
- Academic performance reports.

Acceptance requirements:

- Reports must respect user permissions.
- Tenant reports must never contain another tenant's records.
- Report filters must produce consistent results.

## FR-11: Notifications

The system should support:

- Enrollment status notifications.
- Academic announcements.
- Schedule notifications.
- Result publication notifications.

Initial delivery can use in-app notifications. Email delivery can be added after the core workflow is stable.

---

# 8. Non-Functional Requirements

Non-functional requirements describe how well the system must operate.

## NFR-01: Security

- Use secure password hashing.
- Validate all external input.
- Enforce server-side authorization.
- Prevent SQL injection through safe database access patterns.
- Use HTTPS in production.
- Protect sensitive configuration through environment variables.
- Apply rate limiting to sensitive endpoints.
- Maintain audit logs for important administrative actions.

## NFR-02: Data Isolation

- All tenant-owned data must be tenant-scoped.
- Tenant boundaries must be enforced server-side.
- Cross-tenant foreign-key relationships must be prevented.
- Tenant isolation must have automated integration tests.

## NFR-03: Performance

Initial project targets:

- Common API requests: p95 response time under 500 ms under a defined test workload.
- Common dashboard queries should be optimized with appropriate indexing.
- Pagination must be used for large record collections.
- Heavy reporting should not unnecessarily block normal operations.

These are engineering targets, not measured performance claims.

## NFR-04: Reliability

- Critical operations must use appropriate database transactions.
- Errors must be handled consistently.
- Production database backups must be planned.
- Failed operations must not leave partial academic records.

## NFR-05: Scalability

- Support multiple institutions.
- Use modular application architecture.
- Support increasing student, course, and enrollment records.
- Keep database queries efficient.
- Allow future architectural expansion.

## NFR-06: Maintainability

- TypeScript across frontend and backend.
- Clear module boundaries.
- Consistent naming conventions.
- Reusable components.
- Documented API contracts.
- Automated tests.
- Database migrations under version control.

## NFR-07: Usability and Accessibility

- Responsive desktop and mobile layouts.
- Clear navigation based on user roles.
- Accessible form labels and validation messages.
- Consistent error and success feedback.
- Support keyboard navigation for essential workflows.

## NFR-08: Privacy

- Collect only required personal information.
- Restrict access to sensitive academic records.
- Avoid exposing student information through public endpoints.
- Define data retention and deletion policies.
- Provide institutional control over authorized academic records.

---

# 9. User Journeys

## Journey 01: University onboarding

**Actor:** Platform Super Administrator and University Administrator.

1. Super Admin creates a university tenant.
2. System assigns a unique tenant identifier.
3. University Admin receives an invitation.
4. Admin creates an account.
5. Admin configures institutional details.
6. Admin creates academic departments.
7. University workspace becomes ready for setup.

**Success:** The university has its own secure workspace.

## Journey 02: Student registration

**Actor:** University Admin / Registrar.

1. Staff opens Student Management.
2. Staff creates a student record.
3. System validates required fields.
4. System checks tenant-specific student ID uniqueness.
5. System saves the student.
6. Student account is provisioned through the authorized account workflow.

**Success:** Student profile is available to authorized university users.

## Journey 03: Course setup

**Actor:** University Admin / Registrar.

1. Create an academic term.
2. Select an existing course.
3. Create a course offering.
4. Assign a department.
5. Assign a teacher.
6. Define enrollment capacity.
7. Publish the offering.

**Success:** Eligible students can view the available offering.

## Journey 04: Student enrollment

**Actor:** Student.

1. Student logs in.
2. Opens available courses.
3. Views course information and available seats.
4. Selects an eligible offering.
5. Submits an enrollment request.
6. System checks eligibility and capacity.
7. Request is approved automatically or sent for manual approval according to university policy.
8. Student sees the enrollment status.

**Success:** The enrollment is recorded without duplicate or capacity violations.

## Journey 05: Attendance

**Actor:** Teacher.

1. Teacher logs in.
2. Opens assigned course.
3. Selects an attendance session.
4. Views enrolled students.
5. Marks attendance.
6. Saves attendance records.
7. Students can view their attendance.

**Success:** Attendance is recorded for the correct session and students.

## Journey 06: Result publication

**Actor:** Teacher / Authorized Academic Staff.

1. Teacher opens assigned course offering.
2. Selects an assessment.
3. Enters student marks.
4. System validates marks.
5. Authorized staff reviews results.
6. Results are published.
7. Students can view their grades.

**Success:** Published results are available to the correct students.

---

# 10. MVP Scope

MVP means Minimum Viable Product: the smallest useful version that can demonstrate the product's core value.

## 10.1 Must Have — Version 1.0

- Multi-tenant university onboarding.
- Authentication and authorization.
- University administration.
- Department management.
- Student management.
- Teacher management.
- Academic year and semester management.
- Course management.
- Course offerings and sections.
- Course enrollment.
- Basic attendance management.
- Basic assessment and grade management.
- Role-specific dashboards.
- Essential academic reports.
- Tenant data isolation.
- Testing and deployment.

## 10.2 Should Have — After Core MVP

- In-app notifications.
- Email notifications.
- PDF academic reports.
- Advanced reporting and analytics.
- Enrollment approval workflows.
- Audit log viewer.
- Bulk student import.

## 10.3 Could Have — Future Versions

- AI-powered student assistant.
- AI-assisted academic reporting.
- Intelligent academic recommendations.
- Advanced analytics.
- Automated timetable assistance.
- Integration with external university platforms.

## 10.4 Out of Scope — Initial Release

- Tuition payment processing.
- Payroll and HR management.
- Library management.
- Hostel management.
- Transport management.
- Inventory and procurement.
- Full learning management system.
- Mobile native applications.
- AI-dependent workflows.

These may be considered later after product validation.

---

# 11. Acceptance Criteria

A feature is not complete just because its UI or API exists. It must satisfy its acceptance criteria.

## AC-01: Tenant Isolation

Given University A and University B exist,

When a University A user requests University B's student data,

Then the request must be denied or return a safe not-found response.

## AC-02: Student Creation

Given an authorized university staff member,

When they create a student with valid information,

Then the student must be saved under the correct tenant.

## AC-03: Duplicate Student ID

Given a student ID already exists in the same university,

When another student is created using that ID,

Then the system must reject the duplicate.

The same student ID may be used by a different university.

## AC-04: Course Offering

Given an academic term and course exist,

When an authorized administrator creates a course offering,

Then it must be associated with the correct course, term, tenant and assigned teacher.

## AC-05: Enrollment Capacity

Given an offering has one available seat,

When two students attempt enrollment concurrently,

Then no more than one successful enrollment may consume that seat.

## AC-06: Duplicate Enrollment

Given a student is already enrolled in an offering,

When the same student submits another enrollment request for that offering,

Then the duplicate must be rejected.

## AC-07: Unauthorized Access

Given a student is logged in,

When the student attempts to modify another student's official academic records,

Then the system must deny the request.

## AC-08: Attendance

Given a teacher is assigned to a course offering,

When the teacher records attendance for its enrolled students,

Then attendance must be stored against the correct session and students.

## AC-09: Grade Validation

Given an assessment has a maximum mark,

When a submitted mark exceeds the maximum,

Then the system must reject the invalid mark.

## AC-10: Result Privacy

Given a student is authenticated,

When they request academic results,

Then they must only receive their own authorized results.

## AC-11: Reporting

Given a university administrator requests a student report,

Then the report must include only records belonging to that university and permitted by the user's role.

## AC-12: Production Readiness

The MVP must have:

- Production deployment.
- Secure configuration.
- Database migrations.
- Essential automated tests.
- Error handling.
- Documentation.
- A working demonstration of the core user journeys.

---

# 12. Technical Architecture Direction

## Initial stack

| Layer            | Technology                          |
| ---------------- | ----------------------------------- |
| Frontend         | Next.js                             |
| UI               | TypeScript, Tailwind CSS, shadcn/ui |
| Backend          | Node.js, Express.js                 |
| Language         | TypeScript                          |
| Database         | PostgreSQL                          |
| ORM              | Prisma                              |
| Validation       | Zod                                 |
| API              | REST                                |
| Testing          | Vitest, Supertest                   |
| API testing      | Postman                             |
| Version control  | Git and GitHub                      |
| Frontend hosting | Vercel                              |
| Backend hosting  | Suitable Node.js hosting            |
| Database hosting | Managed PostgreSQL                  |

## Architecture decision

Start with a modular monolith.

Suggested backend modules:

- Authentication
- Tenants
- Users
- Departments
- Students
- Teachers
- Academic Structure
- Courses
- Enrollments
- Attendance
- Assessments
- Results
- Reports
- Notifications

Microservices are not required for the initial product.

## Data architecture principles

- Tenant-aware data model.
- Referential integrity.
- Tenant-scoped uniqueness.
- Appropriate database transactions.
- Auditable academic changes.
- Version-controlled migrations.
- Secure access to personal information.

---

# 13. Product Roadmap

| Phase | Deliverable                                     |
| ----- | ----------------------------------------------- |
| 01    | Product discovery and finalized requirements    |
| 02    | System architecture and UI/UX design            |
| 03    | Database redesign and PostgreSQL implementation |
| 04    | Backend foundation and authentication           |
| 05    | Tenant and institution management               |
| 06    | Academic structure and course management        |
| 07    | Enrollment workflows                            |
| 08    | Attendance and grading                          |
| 09    | Frontend integration and dashboards             |
| 10    | Testing, security and optimization              |
| 11    | Deployment and documentation                    |
| 12    | MVP demonstration and product validation        |

Each phase will have its own tasks, deliverables, tests and completion criteria.

---

# 14. Business Model Direction

## Initial stage: Portfolio project

Primary objective:

- Demonstrate full-stack engineering skills.
- Build a real-world product architecture.
- Develop a strong GitHub repository.
- Create a live project demonstration.
- Use the project in job applications and technical interviews.

## Future stage: SaaS validation

If the product is technically ready, we can explore:

- Interviews with university administrators.
- Feedback from teachers and students.
- Pilot testing with a willing institution.
- Identifying the most valuable features.
- Understanding deployment and support requirements.

## Potential pricing model

Possible future options:

- Institution-based subscription.
- Tiered subscription by features.
- Pricing based on student capacity.
- Custom institutional deployment.

Pricing will not be finalized without customer research.

**Important:** A portfolio project is not automatically a validated business. We will treat commercial launch as a separate decision based on real customer feedback, security, reliability and operational readiness.

---

# 15. Project Success Metrics

Initial engineering and product validation metrics:

| Metric               | Target                                      |
| -------------------- | ------------------------------------------- |
| Tenant isolation     | All critical isolation tests pass           |
| Core user journeys   | All defined MVP journeys work               |
| Duplicate enrollment | Prevented                                   |
| Capacity violations  | Prevented under concurrency tests           |
| Authorization        | All protected actions tested                |
| Automated tests      | Critical business rules covered             |
| API performance      | Defined NFR targets met under test workload |
| Documentation        | Setup, API and deployment documented        |
| Deployment           | Live working demonstration                  |

Commercial success metrics will be defined after interviews and pilot validation.

---

# 16. Assumptions and Open Decisions

These decisions still require detailed design before implementation:

1. Student admission and account provisioning process.
2. Semester versus trimester configuration.
3. Credit and prerequisite rules.
4. Enrollment approval policies.
5. Grading scales and grade calculation rules.
6. Attendance calculation policies.
7. Course withdrawal and retake policies.
8. Institutional role customization.
9. Academic record retention and archival.
10. Data migration from existing university systems.

We must not assume that every university follows the same academic policies.

---

# 17. Definition of Done

The UniManage MVP will be considered complete when:

- All Must-Have features are implemented.
- The defined user journeys work end-to-end.
- Tenant data isolation is verified.
- Role permissions are enforced.
- Critical business rules have automated tests.
- Database constraints preserve data integrity.
- The frontend and backend are integrated.
- The application is deployed.
- Documentation is available.
- The product can be demonstrated to a potential university user.

---

# 18. Final Product Statement

UniManage is a multi-tenant SaaS academic management platform for public and private universities.

Its initial objective is to centralize academic operations, including student and teacher management, departments, course offerings, enrollment, attendance, assessments and results.

It will provide institution-specific configurations and role-based access while maintaining secure tenant data isolation.

The initial release will focus on academic management rather than attempting to replace every university ERP system.

The first development objective is a reliable, working MVP that demonstrates real-world academic workflows. Future commercial development will depend on customer discovery and product validation.

**Project Owner:** Emon Hossain Hira  
**Primary Developer:** Emon Hossain Hira  
**Product:** UniManage  
**Document:** PRD v1.0  
**Status:** Requirements baseline — pending detailed design review

---

**Development principle:** Understand the problem → Define requirements → Design the system → Build → Test → Validate → Deploy.

We will not start coding until the relevant requirements and design decisions for the first development phase are understood and approved.

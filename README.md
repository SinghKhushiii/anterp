# AntERP - AntBox Talent Operations ERP

AntERP is a Flutter Web + Firebase ERP application built for AntBox to manage interns/students, employees, corporates, mentors, career sprints, applications, attendance, leaves, payroll, invoices, documents, readiness scores, and role-based dashboards.

The app is designed as an internal SaaS dashboard version of AntBox's AI Talent Readiness Platform. It uses real Firebase data only. No mock records, seeded demo data, fake dashboard values, or hardcoded chart data are used.

## Live Demo

https://anterp-e28e5.web.app

## Evaluator Login Credentials

| Role | Email | Password | Dashboard |
|---|---|---|---|
| Admin | khushi@gmail.com | khushi | Admin Dashboard |
| Student / Intern | khushis@gmail.com | khushis | Intern Dashboard |
| Employee | khushie@gmail.com | khushie | Employee Dashboard |
| Corporate | khushico@gmail.com | khushico | Corporate Dashboard |

> These accounts are for evaluation only.

## Tech Stack

- Frontend: Flutter Web
- Backend: Firebase
- Authentication: Firebase Authentication
- Database: Cloud Firestore
- Hosting: Firebase Hosting
- State Management: Provider
- Charts: fl_chart
- Tables: data_table_2
- PDF Generation: pdf and printing
- Fonts: Google Fonts
- Utilities: intl, file_picker
- Storage Package: firebase_storage

## Features

### Role-Based Login

Users log in with Firebase Authentication. After login, the app fetches the user document from Firestore and redirects the user to the correct dashboard based on role.

Supported roles:

- Admin
- Student / Intern
- Corporate
- Mentor
- Finance
- Employee

### Admin Dashboard

Admin can manage:

- Students / interns
- Employees
- Corporates
- Career sprints
- Applications
- Readiness scores
- PPO offers
- Leaves
- Attendance
- Payroll
- Documents
- Invoices
- Reports

Admin dashboard metrics are calculated from Firestore only.

### Intern Dashboard

Interns can access:

- Explore sprints
- My applications
- Readiness score
- Certificates
- PPO status
- Profile
- Attendance
- Notifications

### Corporate Dashboard

Corporates can access:

- Company profile
- My sprints
- Applicants
- Shortlisted candidates
- PPO offers
- Invoices
- Reports
- Attendance

### Employee Dashboard

Employees can access:

- Profile
- Apply leave
- My leave balance
- My leave history
- Attendance
- Notifications
- Payroll records

### Mentor Dashboard

Mentors can access:

- Assigned sprints
- Student submissions
- Evaluations
- Readiness reports
- Certificates
- Leaves
- Attendance

### Finance Dashboard

Finance users can access:

- Invoices
- Payments
- Receipts
- Revenue reports
- Documents
- Payroll
- Attendance
- Leaves

## Attendance Module

Attendance is recorded using real user action.

For users, attendance includes:

- Selfie proof
- Browser location
- Auto-filled date and time
- Auto-filled user name, role, and linked ID
- Present status after validation

Attendance is allowed only near the configured KIIT Campus 3 location.

Attendance percentage is calculated as:

```text
Present attendance records / Total attendance records * 100
Leave Module
Leave management includes:

Apply leave
Leave history
Leave balance
Admin approval
Admin rejection
Pending, Approved, Rejected, and Cancelled statuses
Date picker
Automatic number of leave days calculation
Leave rule:

1 leave per month
Unused leave can carry forward
Maximum accumulation is 3 months
Balance updates only after admin approval
Payroll Module
Payroll includes:

Salary structures
Payroll records
Payment status tracking
Admin/Finance payroll management
Employee payroll visibility
Readiness Score
Mentor evaluations calculate readiness score using:

technicalScore * 0.40 +
problemSolvingScore * 0.25 +
communicationScore * 0.15 +
teamworkScore * 0.10 +
creativityScore * 0.10
Readiness levels:

90-100: Excellent
75-89: Job Ready
60-74: Needs Improvement
Below 60: Not Ready
PDF and Documents
The app supports PDF generation using real Firestore data.

PDF/document types include:

Profile PDF
Certificates
Readiness reports
PPO letters
Invoices
Receipts
Leave reports
Firestore Collections
Main collections:

users
students
employees
corporates
mentors
sprints
applications
evaluations
readiness_scores
ppo_offers
invoices
receipts
certificates
documents
notifications
audit_logs
counters
leaves
leave_balances
attendance
salary_structures
payroll_records
Auto ID Generation
Records use readable auto-generated IDs through Firestore counters.

Examples:

ANT-STU-2026-0001
ANT-EMP-2026-0001
ANT-CORP-2026-0001
ANT-SPR-2026-0001
ANT-APP-2026-0001
ANT-INV-2026-0001
ANT-LEV-2026-0001
IDs are generated with Firestore transactions to avoid duplicates.

Setup Instructions
Install dependencies:

flutter pub get
Run locally:

flutter run -d chrome
Build web:

flutter build web
Deploy to Firebase Hosting:

firebase deploy --only hosting
Firebase Setup
Enable these Firebase services:

Authentication
Email/password sign-in
Cloud Firestore
Firebase Hosting
Firebase Storage if file upload support is needed
Generate Firebase options:

flutterfire configure
Important Note
This project does not use mock data. If Firestore has no records, dashboards and tables show empty states instead of fake values.
```

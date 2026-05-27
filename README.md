# AntERP - AntBox Talent Operations ERP

AntERP is a Flutter Web + Firebase ERP application built for AntBox to manage interns/students, employees, corporates, mentors, career sprints, applications, attendance, leaves, payroll, invoices, documents, readiness scores, and role-based dashboards.

The app is designed as an internal SaaS dashboard version of AntBox's AI Talent Readiness Platform. It uses real Firebase data only. No mock records, seeded demo data, fake dashboard values, or hardcoded chart data are used.

## Live Demo

Deployed app: https://anterp-e28e5.web.app

## Evaluator Login Credentials

Use the following test accounts to review role-based dashboards.

| Role | Email | Password | Dashboard |
|---|---|---|---|
| Admin | khushi@gmail.com | khushi | Admin Dashboard |
| Student / Intern | khushis@gmail.com | khushis | Intern Dashboard |
| Employee | khushie@gmail.com | khushie | Employee Dashboard |
| Corporate | khushico@gmail.com | khushico | Corporate Dashboard |

Note: These credentials are for evaluation only. Change or remove them after evaluation, especially if the repository is public.

## Tech Stack

- Frontend: Flutter Web
- Backend: Firebase
- Authentication: Firebase Authentication with email/password
- Database: Cloud Firestore
- Storage-ready layer: Firebase Storage package included, but Firebase Storage may require billing setup
- State management: Provider
- Charts: fl_chart
- Tables: data_table_2
- PDF generation: pdf and printing
- Fonts: Google Fonts
- Utilities: intl, file_picker
- Hosting: Firebase Hosting

## Main Features

### Authentication and Roles

- Firebase email/password login
- Admin-assisted account creation
- User role is fetched from Firestore after login
- No manual role selection on login
- Route protection based on role
- Different dashboards and menus for each role

Supported roles:

- Admin
- Student / Intern
- Corporate
- Mentor
- Finance
- Employee

### Admin Dashboard

Admin can manage and monitor the full ERP system:

- Students / interns
- Employees
- Corporates
- Career sprints
- Applications
- Readiness engine
- Mentors
- PPO offers
- Leaves
- Attendance
- Payroll
- Documents
- Invoices
- Reports
- Settings

Dashboard metrics are calculated from Firestore, including:

- Total students
- Total employees
- Active corporates
- Ongoing sprints
- Applications received
- PPOs issued
- Generated documents
- Pending invoices
- Pending leave requests
- Attendance records
- Attendance percentage
- Average readiness score

### Intern / Student Dashboard

Students, shown as interns in the UI, can access:

- Intern dashboard
- Explore sprints
- My applications
- Readiness score
- Certificates
- PPO status
- Profile
- Notifications
- Attendance

Intern data is filtered using the logged-in user's linked profile ID.

### Corporate Dashboard

Corporate users can access:

- Company dashboard
- My sprints
- Talent pool
- Applicants
- Shortlisted candidates
- PPO offers
- Invoices
- Reports
- Company profile
- Attendance

Corporate users can create sprints linked to their company profile.

### Employee Dashboard

Employees can access:

- Employee dashboard
- Profile
- Apply leave
- My leave balance
- My leave history
- Notifications
- Attendance
- Payroll / payslip records where applicable

### Mentor Dashboard

Mentors can access:

- Assigned sprints
- Student submissions
- Evaluations
- Readiness reports
- Certificates
- Leaves
- Attendance

Mentor evaluations calculate readiness score using:

```text
technicalScore * 0.40 +
problemSolvingScore * 0.25 +
communicationScore * 0.15 +
teamworkScore * 0.10 +
creativityScore * 0.10
```

### Finance Dashboard

Finance users can access:

- Finance dashboard
- Invoices
- Payments
- Receipts
- Revenue reports
- Documents
- Payroll
- Attendance
- Leaves

## Attendance Module

Attendance is recorded from real user action only.

For non-admin users, attendance works through:

- Selfie capture / proof image
- Browser location capture
- Date and time auto-filled by the app
- Logged-in user name, role, and linked ID auto-filled by the app
- Status saved as Present when validation passes

Location validation is configured for KIIT Campus 3. Attendance is accepted only when the user's browser location is near the configured campus coordinates.

Attendance percentage is calculated as:

```text
Present attendance records / Total attendance records * 100
```

Each user can see only their own attendance records. Admin can see all attendance records.

## Leave Management

The leave module supports:

- Apply leave
- Leave history
- Leave balance
- Admin approval
- Admin rejection
- Pending, Approved, Rejected, and Cancelled statuses
- Calendar-style date selection
- Automatic number of days calculation

Leave rules:

- 1 leave is available per month
- Unused leave can carry forward
- Maximum accumulation is 3 months
- Balance updates only after approval
- Rejected or cancelled leave does not reduce balance

## Payroll Module

Payroll supports:

- Salary structures
- Payroll records
- Payment status tracking
- Role-based access
- Finance/admin payroll management
- Employee/mentor/finance personal payroll visibility where applicable

Payroll data is stored in Firestore and is not generated from mock data.

## Documents and PDF Generation

The app includes PDF generation support using the `pdf` and `printing` packages.

Supported document flows include:

- Profile PDF
- Certificates
- Readiness reports
- PPO letters
- Invoices
- Receipts
- Leave reports
- Payroll-related documents where applicable

Generated documents use real Firestore record data only.

## Firestore Data Rule

AntERP follows a strict real-data rule:

- No mock data
- No dummy dashboard numbers
- No fake charts
- No demo users seeded automatically
- No static records

All visible data comes from:

- Firebase Authentication
- Cloud Firestore
- User-created records through app forms
- Uploaded or captured user data

If a collection has no records, the app shows an empty state such as:

- No students added yet
- No applications received yet
- No attendance records found
- No leave records found
- No invoices generated yet

## Important Firestore Collections

Main collections used by the app:

- users
- students
- employees
- corporates
- mentors
- sprints
- applications
- evaluations
- readiness_scores
- ppo_offers
- invoices
- receipts
- certificates
- documents
- notifications
- audit_logs
- counters
- leaves
- leave_balances
- attendance
- salary_structures
- payroll_records

## User Document Structure

Every authenticated user must have a matching Firestore user document:

```text
users/{uid}
```

Example:

```json
{
  "uid": "Firebase Auth UID",
  "name": "Khushi",
  "email": "khushi@gmail.com",
  "role": "admin",
  "linkedId": "ANT-EMP-2026-0001",
  "status": "active",
  "createdAt": "timestamp"
}
```

The app uses `role` and `linkedId` to decide dashboard access and data visibility.

## Auto ID Generation

New records receive readable IDs using Firestore transactions.

Examples:

- ANT-STU-2026-0001
- ANT-EMP-2026-0001
- ANT-CORP-2026-0001
- ANT-SPR-2026-0001
- ANT-APP-2026-0001
- ANT-INV-2026-0001
- ANT-LEV-2026-0001

Counters are stored in:

```text
counters/{module}
```

The transaction-based counter prevents duplicate readable IDs.

## Local Setup

### 1. Install Flutter

Make sure Flutter is installed and web support is enabled:

```powershell
flutter doctor
flutter config --enable-web
```

### 2. Install Dependencies

```powershell
flutter pub get
```

### 3. Configure Firebase

Install FlutterFire CLI if needed:

```powershell
dart pub global activate flutterfire_cli
```

Then run:

```powershell
flutterfire configure
```

This generates or updates:

```text
lib/firebase_options.dart
```

### 4. Enable Firebase Products

In Firebase Console:

- Enable Authentication
- Enable Email/Password sign-in
- Enable Cloud Firestore
- Enable Firebase Hosting
- Enable Firebase Storage only if billing is available and file uploads are required

### 5. Run Locally

```powershell
flutter run -d chrome
```

## Build and Deploy

Build Flutter Web:

```powershell
flutter build web
```

Deploy to Firebase Hosting:

```powershell
firebase deploy --only hosting
```

Deploy Firestore rules if needed:

```powershell
firebase deploy --only firestore:rules
```

## Firebase Hosting Configuration

The hosting public directory should be:

```text
build/web
```

For Flutter web routing, Firebase Hosting should rewrite all routes to:

```text
/index.html
```

## Security Notes

- Do not expose permanent production passwords in a public repository.
- Evaluator credentials should be temporary.
- Firestore rules should restrict users by role and linked ID.
- Admin has full access.
- Students/interns, employees, corporates, mentors, and finance users should only access allowed records.

## Project Structure

```text
lib/
  core/
    constants/
    routes/
    theme/
    utils/
  models/
  providers/
  screens/
    admin/
    auth/
    corporate/
    employee/
    finance/
    mentor/
    shared/
    splash/
    student/
  services/
  widgets/
    cards/
    charts/
    common/
    forms/
    layout/
    tables/
```

## Notes for Evaluators

- Login with one of the provided role accounts.
- Each role opens a different dashboard.
- Dashboards show only real Firestore data.
- Some screens may show empty states if no records have been created yet.
- Attendance requires browser location permission.
- Attendance works only near the configured KIIT Campus 3 location.
- Storage upload features may require Firebase Storage billing setup.

## Author

AntERP was built as a Flutter Web and Firebase ERP system for AntBox talent operations.
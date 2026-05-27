import 'package:flutter/material.dart';
import '../../widgets/tables/searchable_data_table.dart';
import 'management_screen.dart';

const studentFields = [
  FieldSpec('name', 'Name', requiredField: true),
  FieldSpec('email', 'Email', requiredField: true),
  FieldSpec('phone', 'Phone'),
  FieldSpec('college', 'College'),
  FieldSpec('branch', 'Branch'),
  FieldSpec('year', 'Year'),
  FieldSpec('skills', 'Skills comma separated'),
  FieldSpec('resumeUrl', 'Resume URL', fileUpload: true),
  FieldSpec('linkedinUrl', 'LinkedIn URL'),
  FieldSpec('githubUrl', 'GitHub URL'),
  FieldSpec('portfolioUrl', 'Portfolio URL'),
  FieldSpec('readinessScore', 'Readiness Score', numeric: true),
  FieldSpec('status', 'Status', options: ['active', 'inactive']),
];

const employeeFields = [
  FieldSpec('name', 'Name', requiredField: true),
  FieldSpec('email', 'Email', requiredField: true),
  FieldSpec('phone', 'Phone'),
  FieldSpec('department', 'Department'),
  FieldSpec('designation', 'Designation'),
  FieldSpec('role', 'Role', options: ['employee', 'mentor', 'finance', 'admin']),
  FieldSpec('joiningDate', 'Joining Date'),
  FieldSpec('status', 'Status', options: ['active', 'inactive']),
  FieldSpec('profilePhotoUrl', 'Profile Photo URL', fileUpload: true),
];

const corporateFields = [
  FieldSpec('companyName', 'Company Name', requiredField: true),
  FieldSpec('industry', 'Industry'),
  FieldSpec('contactPerson', 'Contact Person'),
  FieldSpec('email', 'Email', requiredField: true),
  FieldSpec('phone', 'Phone'),
  FieldSpec('website', 'Website'),
  FieldSpec('activeSprints', 'Active Sprints', numeric: true),
  FieldSpec('totalApplicants', 'Total Applicants', numeric: true),
  FieldSpec('shortlistedCandidates', 'Shortlisted Candidates', numeric: true),
  FieldSpec('paymentStatus', 'Payment Status', options: ['Pending', 'Paid', 'Overdue', 'Cancelled']),
  FieldSpec('status', 'Status', options: ['active', 'inactive']),
];

const sprintFields = [
  FieldSpec('title', 'Title', requiredField: true),
  FieldSpec('corporateId', 'Corporate', lookupCollection: 'corporates', lookupIdField: 'corporateId', lookupLabelFields: ['companyName'], lookupFill: {'corporateName': 'companyName'}),
  FieldSpec('corporateName', 'Corporate Name', readOnly: true),
  FieldSpec('domain', 'Domain'),
  FieldSpec('description', 'Description', multiline: true),
  FieldSpec('skillsRequired', 'Skills Required comma separated'),
  FieldSpec('duration', 'Duration'),
  FieldSpec('startDate', 'Start Date'),
  FieldSpec('endDate', 'End Date'),
  FieldSpec('applicationDeadline', 'Application Deadline'),
  FieldSpec('numberOfSeats', 'Number Of Seats', numeric: true),
  FieldSpec('mentorId', 'Mentor', lookupCollection: 'mentors', lookupIdField: 'mentorId', lookupLabelFields: ['name', 'domain']),
  FieldSpec('status', 'Status', options: ['Draft', 'Open', 'Ongoing', 'Evaluation', 'Completed', 'Closed']),
];

const applicationFields = [
  FieldSpec('applicationDate', 'Application Date'),
  FieldSpec('studentId', 'Student', requiredField: true, lookupCollection: 'students', lookupIdField: 'studentId', lookupLabelFields: ['name', 'email'], lookupFill: {'studentName': 'name', 'resumeUrl': 'resumeUrl', 'portfolioUrl': 'portfolioUrl'}),
  FieldSpec('studentName', 'Student Name', readOnly: true),
  FieldSpec('sprintId', 'Sprint', requiredField: true, lookupCollection: 'sprints', lookupIdField: 'sprintId', lookupLabelFields: ['title', 'corporateName'], lookupFill: {'sprintTitle': 'title', 'corporateId': 'corporateId'}),
  FieldSpec('sprintTitle', 'Sprint Title', readOnly: true),
  FieldSpec('corporateId', 'Corporate', lookupCollection: 'corporates', lookupIdField: 'corporateId', lookupLabelFields: ['companyName'], lookupFill: {'corporateName': 'companyName'}),
  FieldSpec('resumeUrl', 'Resume URL', fileUpload: true),
  FieldSpec('portfolioUrl', 'Portfolio URL'),
  FieldSpec('screeningStatus', 'Screening Status', options: ['Applied', 'Under Review', 'Shortlisted', 'Rejected', 'Selected', 'Completed']),
  FieldSpec('shortlistStatus', 'Shortlist Status', options: ['Applied', 'Under Review', 'Shortlisted', 'Rejected', 'Selected', 'Completed']),
  FieldSpec('finalStatus', 'Final Status', options: ['Applied', 'Under Review', 'Shortlisted', 'Rejected', 'Selected', 'Completed']),
];

const readinessFields = [
  FieldSpec('studentId', 'Student', requiredField: true, lookupCollection: 'students', lookupIdField: 'studentId', lookupLabelFields: ['name', 'email'], lookupFill: {'studentName': 'name', 'resumeUrl': 'resumeUrl', 'portfolioUrl': 'portfolioUrl'}),
  FieldSpec('sprintId', 'Sprint', lookupCollection: 'sprints', lookupIdField: 'sprintId', lookupLabelFields: ['title', 'corporateName'], lookupFill: {'sprintTitle': 'title', 'corporateId': 'corporateId'}),
  FieldSpec('evaluationId', 'Evaluation ID'),
  FieldSpec('technicalScore', 'Technical Score', numeric: true),
  FieldSpec('problemSolvingScore', 'Problem Solving Score', numeric: true),
  FieldSpec('communicationScore', 'Communication Score', numeric: true),
  FieldSpec('teamworkScore', 'Teamwork Score', numeric: true),
  FieldSpec('creativityScore', 'Creativity Score', numeric: true),
  FieldSpec('overallScore', 'Overall Score', numeric: true),
  FieldSpec('level', 'Level', options: ['Excellent', 'Job Ready', 'Needs Improvement', 'Not Ready']),
  FieldSpec('recommendation', 'Recommendation', multiline: true),
];

const evaluationFields = [
  FieldSpec('studentId', 'Student', requiredField: true, lookupCollection: 'students', lookupIdField: 'studentId', lookupLabelFields: ['name', 'email'], lookupFill: {'studentName': 'name', 'resumeUrl': 'resumeUrl', 'portfolioUrl': 'portfolioUrl'}),
  FieldSpec('sprintId', 'Sprint', requiredField: true, lookupCollection: 'sprints', lookupIdField: 'sprintId', lookupLabelFields: ['title', 'corporateName'], lookupFill: {'sprintTitle': 'title', 'corporateId': 'corporateId'}),
  FieldSpec('mentorId', 'Mentor', lookupCollection: 'mentors', lookupIdField: 'mentorId', lookupLabelFields: ['name', 'domain']),
  FieldSpec('technicalScore', 'Technical Score', numeric: true),
  FieldSpec('problemSolvingScore', 'Problem Solving Score', numeric: true),
  FieldSpec('communicationScore', 'Communication Score', numeric: true),
  FieldSpec('teamworkScore', 'Teamwork Score', numeric: true),
  FieldSpec('creativityScore', 'Creativity Score', numeric: true),
  FieldSpec('overallScore', 'Overall Score', numeric: true),
  FieldSpec('feedback', 'Feedback', multiline: true),
  FieldSpec('recommendation', 'Recommendation', multiline: true),
];

const invoiceFields = [
  FieldSpec('corporateId', 'Corporate ID', requiredField: true),
  FieldSpec('corporateName', 'Corporate Name', readOnly: true),
  FieldSpec('serviceName', 'Service Name'),
  FieldSpec('numberOfCandidates', 'Number Of Candidates', numeric: true),
  FieldSpec('amount', 'Amount', numeric: true),
  FieldSpec('gst', 'GST', numeric: true),
  FieldSpec('totalAmount', 'Total Amount', numeric: true),
  FieldSpec('dueDate', 'Due Date'),
  FieldSpec('paymentStatus', 'Payment Status', options: ['Pending', 'Paid', 'Overdue', 'Cancelled']),
  FieldSpec('invoicePdfUrl', 'Invoice PDF URL', fileUpload: true),
];

const salaryStructureFields = [
  FieldSpec('employeeId', 'Employee', requiredField: true, lookupCollection: 'employees', lookupIdField: 'employeeId', lookupLabelFields: ['name', 'email'], lookupFill: {'employeeName': 'name', 'role': 'role'}),
  FieldSpec('employeeName', 'Employee Name', readOnly: true),
  FieldSpec('role', 'Role', readOnly: true),
  FieldSpec('baseSalary', 'Base Salary', numeric: true),
  FieldSpec('allowances', 'Allowances', numeric: true),
  FieldSpec('deductions', 'Deductions', numeric: true),
  FieldSpec('effectiveFrom', 'Effective From'),
  FieldSpec('status', 'Status', options: ['Active', 'Inactive']),
];

const payrollFields = [
  FieldSpec('employeeId', 'Employee', requiredField: true, lookupCollection: 'employees', lookupIdField: 'employeeId', lookupLabelFields: ['name', 'email'], lookupFill: {'employeeName': 'name', 'role': 'role'}),
  FieldSpec('employeeName', 'Employee Name', readOnly: true),
  FieldSpec('role', 'Role', readOnly: true),
  FieldSpec('month', 'Month', numeric: true),
  FieldSpec('year', 'Year', numeric: true),
  FieldSpec('baseSalary', 'Base Salary', numeric: true),
  FieldSpec('allowances', 'Allowances', numeric: true),
  FieldSpec('deductions', 'Deductions', numeric: true),
  FieldSpec('leaveDeductions', 'Leave Deductions', numeric: true),
  FieldSpec('attendanceDeductions', 'Attendance Deductions', numeric: true),
  FieldSpec('grossSalary', 'Gross Salary', numeric: true),
  FieldSpec('netPayable', 'Net Payable', numeric: true),
  FieldSpec('paymentStatus', 'Payment Status', options: ['Pending', 'Paid', 'On Hold', 'Cancelled']),
  FieldSpec('paidAt', 'Paid At'),
  FieldSpec('payslipPdfUrl', 'Payslip PDF URL', fileUpload: true),
  FieldSpec('notes', 'Notes', multiline: true),
];
const ppoFields = [
  FieldSpec('studentId', 'Student', requiredField: true, lookupCollection: 'students', lookupIdField: 'studentId', lookupLabelFields: ['name', 'email'], lookupFill: {'studentName': 'name', 'resumeUrl': 'resumeUrl', 'portfolioUrl': 'portfolioUrl'}),
  FieldSpec('studentName', 'Student Name', readOnly: true),
  FieldSpec('corporateId', 'Corporate', lookupCollection: 'corporates', lookupIdField: 'corporateId', lookupLabelFields: ['companyName'], lookupFill: {'corporateName': 'companyName'}),
  FieldSpec('companyName', 'Company Name'),
  FieldSpec('sprintId', 'Sprint', lookupCollection: 'sprints', lookupIdField: 'sprintId', lookupLabelFields: ['title', 'corporateName'], lookupFill: {'sprintTitle': 'title', 'corporateId': 'corporateId'}),
  FieldSpec('roleOffered', 'Role Offered'),
  FieldSpec('package', 'Package'),
  FieldSpec('joiningDate', 'Joining Date'),
  FieldSpec('status', 'Status', options: ['Draft', 'Issued', 'Accepted', 'Rejected', 'Expired']),
  FieldSpec('offerLetterUrl', 'Offer Letter URL', fileUpload: true),
];

const documentFields = [
  FieldSpec('type', 'Type', options: ['Certificate', 'Readiness Report', 'Invoice', 'PPO Letter', 'Receipt', 'Leave Report', 'Payslip']),
  FieldSpec('linkedEntityId', 'Linked Entity ID'),
  FieldSpec('studentId', 'Student ID'),
  FieldSpec('employeeId', 'Employee', lookupCollection: 'employees', lookupIdField: 'employeeId', lookupLabelFields: ['name', 'email'], lookupFill: {'employeeName': 'name', 'role': 'role'}),
  FieldSpec('corporateId', 'Corporate', lookupCollection: 'corporates', lookupIdField: 'corporateId', lookupLabelFields: ['companyName'], lookupFill: {'corporateName': 'companyName'}),
  FieldSpec('sprintId', 'Sprint', lookupCollection: 'sprints', lookupIdField: 'sprintId', lookupLabelFields: ['title', 'corporateName'], lookupFill: {'sprintTitle': 'title', 'corporateId': 'corporateId'}),
  FieldSpec('title', 'Title', requiredField: true),
  FieldSpec('pdfUrl', 'PDF URL', fileUpload: true),
  FieldSpec('status', 'Status', options: ['Generated', 'Draft', 'Archived']),
];

const leaveFields = [
  FieldSpec('employeeId', 'Employee', requiredField: true, lookupCollection: 'employees', lookupIdField: 'employeeId', lookupLabelFields: ['name', 'email'], lookupFill: {'employeeName': 'name', 'role': 'role'}),
  FieldSpec('employeeName', 'Employee Name', readOnly: true),
  FieldSpec('role', 'Role', readOnly: true),
  FieldSpec('month', 'Month', numeric: true),
  FieldSpec('year', 'Year', numeric: true),
  FieldSpec('leaveType', 'Leave Type', options: ['Casual Leave', 'Sick Leave', 'Emergency Leave', 'Personal Leave']),
  FieldSpec('startDate', 'Start Date', requiredField: true),
  FieldSpec('endDate', 'End Date', requiredField: true),
  FieldSpec('numberOfDays', 'Number Of Days', numeric: true, readOnly: true),
  FieldSpec('reason', 'Reason', multiline: true),
  FieldSpec('status', 'Status', options: ['Pending', 'Approved', 'Rejected', 'Cancelled']),
  FieldSpec('approvedBy', 'Approved By'),
  FieldSpec('rejectionReason', 'Rejection Reason', multiline: true),
];

const notificationFields = [
  FieldSpec('userId', 'User ID'),
  FieldSpec('linkedId', 'Linked ID'),
  FieldSpec('title', 'Title', requiredField: true),
  FieldSpec('body', 'Body', multiline: true),
  FieldSpec('type', 'Type', options: ['info', 'success', 'warning', 'error']),
  FieldSpec('read', 'Read'),
];

const attendanceFields = [
  FieldSpec('personId', 'Person ID', requiredField: true),
  FieldSpec('personName', 'Person Name'),
  FieldSpec('role', 'Role', options: ['admin', 'student', 'corporate', 'mentor', 'finance', 'employee']),
  FieldSpec('date', 'Date'),
  FieldSpec('month', 'Month', numeric: true),
  FieldSpec('year', 'Year', numeric: true),
  FieldSpec('checkInTime', 'Check In Time'),
  FieldSpec('checkOutTime', 'Check Out Time'),
  FieldSpec('totalHours', 'Total Hours', numeric: true),
  FieldSpec('status', 'Status', options: ['Present', 'Absent', 'Late', 'Half Day', 'Leave']),
  FieldSpec('location', 'Location', readOnly: true),
  FieldSpec('latitude', 'Latitude', numeric: true, readOnly: true),
  FieldSpec('longitude', 'Longitude', numeric: true, readOnly: true),
  FieldSpec('locationAccuracy', 'Location Accuracy (m)', numeric: true, readOnly: true),
  FieldSpec('locationCapturedAt', 'Location Captured At', readOnly: true),
  FieldSpec('selfieProofUrl', 'Selfie Proof', readOnly: true),
  FieldSpec('selfieCapturedAt', 'Selfie Captured At', readOnly: true),
  FieldSpec('sprintId', 'Sprint', lookupCollection: 'sprints', lookupIdField: 'sprintId', lookupLabelFields: ['title', 'corporateName'], lookupFill: {'sprintTitle': 'title', 'corporateId': 'corporateId', 'corporateName': 'corporateName'}),
  FieldSpec('sprintTitle', 'Sprint Title', readOnly: true),
  FieldSpec('corporateId', 'Corporate ID'),
  FieldSpec('corporateName', 'Corporate Name', readOnly: true),
  FieldSpec('mentorId', 'Mentor ID'),
  FieldSpec('markedByUid', 'Marked By UID', readOnly: true),
  FieldSpec('markedByName', 'Marked By Name', readOnly: true),
  FieldSpec('notes', 'Notes', multiline: true),
];

const attendanceQuickFields = [
  FieldSpec('location', 'Location', readOnly: true),
  FieldSpec('latitude', 'Latitude', numeric: true, readOnly: true),
  FieldSpec('longitude', 'Longitude', numeric: true, readOnly: true),
  FieldSpec('locationAccuracy', 'Location Accuracy (m)', numeric: true, readOnly: true),
  FieldSpec('locationCapturedAt', 'Location Captured At', readOnly: true),
  FieldSpec('selfieProofUrl', 'Selfie Proof', readOnly: true),
  FieldSpec('selfieCapturedAt', 'Selfie Captured At', readOnly: true),
];
Widget attendanceScreen({String active = 'Attendance'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'attendance',
  idField: 'attendanceId',
  emptyMessage: 'No attendance records found',
  columns: const ['Attendance Id', 'Person Name', 'Role', 'Date', 'Status', 'Location', 'Total Hours'],
  fields: attendanceFields,
);

Widget studentAttendanceScreen({bool autoOpenAdd = false}) => ManagementScreen(
  title: 'My Attendance',
  active: 'My Attendance',
  collection: 'attendance',
  idField: 'attendanceId',
  emptyMessage: 'No attendance records found',
  columns: const ['Attendance Id', 'Person Name', 'Date', 'Status', 'Location', 'Total Hours'],
  fields: attendanceQuickFields,
  queryBuilder: (q, auth) => q.where('personId', isEqualTo: auth.appUser?.linkedId ?? ''),
  autoOpenAdd: autoOpenAdd,
  canDelete: false,
);

Widget corporateAttendanceScreen({bool autoOpenAdd = false}) => ManagementScreen(
  title: 'My Attendance',
  active: 'My Attendance',
  collection: 'attendance',
  idField: 'attendanceId',
  emptyMessage: 'No attendance records found',
  columns: const ['Attendance Id', 'Person Name', 'Role', 'Date', 'Status', 'Location', 'Check In Time'],
  fields: attendanceQuickFields,
  queryBuilder: (q, auth) => q.where('personId', isEqualTo: auth.appUser?.linkedId ?? ''),
  autoOpenAdd: autoOpenAdd,
  canDelete: false,
);

Widget mentorAttendanceScreen({bool autoOpenAdd = false}) => ManagementScreen(
  title: 'My Attendance',
  active: 'My Attendance',
  collection: 'attendance',
  idField: 'attendanceId',
  emptyMessage: 'No attendance records found',
  columns: const ['Attendance Id', 'Person Name', 'Role', 'Date', 'Status', 'Location'],
  fields: attendanceQuickFields,
  queryBuilder: (q, auth) => q.where('personId', isEqualTo: auth.appUser?.linkedId ?? ''),
  autoOpenAdd: autoOpenAdd,
  canDelete: false,
);

Widget financeAttendanceScreen({bool autoOpenAdd = false}) => ManagementScreen(
  title: 'My Attendance',
  active: 'My Attendance',
  collection: 'attendance',
  idField: 'attendanceId',
  emptyMessage: 'No attendance records found',
  columns: const ['Attendance Id', 'Person Name', 'Date', 'Status', 'Location', 'Check In Time', 'Total Hours'],
  fields: attendanceQuickFields,
  queryBuilder: (q, auth) => q.where('personId', isEqualTo: auth.appUser?.linkedId ?? ''),
  autoOpenAdd: autoOpenAdd,
  canDelete: false,
);
Widget employeeAttendanceScreen({bool autoOpenAdd = false}) => ManagementScreen(
  title: 'My Attendance',
  active: 'My Attendance',
  collection: 'attendance',
  idField: 'attendanceId',
  emptyMessage: 'No attendance records found',
  columns: const ['Attendance Id', 'Person Name', 'Date', 'Status', 'Location', 'Check In Time', 'Total Hours'],
  fields: attendanceQuickFields,
  queryBuilder: (q, auth) => q.where('personId', isEqualTo: auth.appUser?.linkedId ?? ''),
  autoOpenAdd: autoOpenAdd,
  canDelete: false,
);
Widget studentsScreen({bool autoOpenAdd = false}) => ManagementScreen(
  title: 'Students',
  active: 'Students',
  collection: 'students',
  idField: 'studentId',
  emptyMessage: 'No students added yet',
  columns: const ['Student Id', 'Name', 'Email', 'College', 'Branch', 'Year', 'Status', 'Account Status'],
  fields: studentFields,
  autoOpenAdd: autoOpenAdd,
);

Widget employeesScreen({bool autoOpenAdd = false}) => ManagementScreen(
  title: 'Employees',
  active: 'Employees',
  collection: 'employees',
  idField: 'employeeId',
  emptyMessage: 'No employees added yet',
  columns: const ['Employee Id', 'Name', 'Email', 'Department', 'Designation', 'Role', 'Status', 'Account Status'],
  fields: employeeFields,
  autoOpenAdd: autoOpenAdd,
);

Widget corporatesScreen({bool autoOpenAdd = false}) => ManagementScreen(
  title: 'Corporates',
  active: 'Corporates',
  collection: 'corporates',
  idField: 'corporateId',
  emptyMessage: 'No corporates added yet',
  columns: const ['Corporate Id', 'Company Name', 'Industry', 'Contact Person', 'Email', 'Payment Status', 'Status', 'Account Status'],
  fields: corporateFields,
  autoOpenAdd: autoOpenAdd,
);

Widget mentorsScreen() => ManagementScreen(
  title: 'Mentors',
  active: 'Mentors',
  collection: 'mentors',
  idField: 'mentorId',
  emptyMessage: 'No mentors added yet',
  columns: const ['Mentor Id', 'Name', 'Email', 'Domain', 'Status', 'Account Status'],
  fields: const [
    FieldSpec('name', 'Name', requiredField: true),
    FieldSpec('email', 'Email', requiredField: true),
    FieldSpec('phone', 'Phone'),
    FieldSpec('domain', 'Domain'),
    FieldSpec('skills', 'Skills comma separated'),
    FieldSpec('assignedSprintIds', 'Assigned Sprint IDs comma separated'),
    FieldSpec('status', 'Status', options: ['active', 'inactive']),
  ],
);

Widget sprintsScreen({String active = 'Career Sprints', bool autoOpenAdd = false}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'sprints',
  idField: 'sprintId',
  emptyMessage: 'No sprints created yet',
  columns: const ['Sprint Id', 'Title', 'Corporate Name', 'Domain', 'Mentor Id', 'Status'],
  fields: sprintFields,
  autoOpenAdd: autoOpenAdd,
);

Widget applicationsScreen({String active = 'Applications'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'applications',
  idField: 'applicationId',
  emptyMessage: 'No applications received yet',
  columns: const ['Application Id', 'Student Name', 'Sprint Title', 'Screening Status', 'Shortlist Status', 'Final Status'],
  fields: applicationFields,
  extraActions: const [
    TableAction(id: 'shortlistApplication', label: 'Shortlist', icon: Icons.playlist_add_check),
    TableAction(id: 'rejectApplication', label: 'Reject', icon: Icons.cancel_outlined),
    TableAction(id: 'selectApplication', label: 'Select', icon: Icons.check_circle_outline),
    TableAction(id: 'completeApplication', label: 'Complete', icon: Icons.done_all),
  ],
);

Widget readinessScreen({String active = 'Readiness Engine'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'readiness_scores',
  idField: 'scoreId',
  emptyMessage: 'No readiness scores found',
  columns: const ['Score Id', 'Student Id', 'Sprint Id', 'Overall Score', 'Level'],
  fields: readinessFields,
);

Widget evaluationsScreen({String active = 'Evaluations'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'evaluations',
  idField: 'evaluationId',
  emptyMessage: 'No evaluations found',
  columns: const ['Evaluation Id', 'Student Id', 'Sprint Id', 'Mentor Id', 'Overall Score'],
  fields: evaluationFields,
);

Widget invoicesScreen({String active = 'Invoices', bool autoOpenAdd = false}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'invoices',
  idField: 'invoiceId',
  emptyMessage: 'No invoices generated yet',
  columns: const ['Invoice Id', 'Corporate Name', 'Service Name', 'Total Amount', 'Payment Status'],
  fields: invoiceFields,
  autoOpenAdd: autoOpenAdd,
  extraActions: const [
    TableAction(id: 'markPaid', label: 'Mark as Paid', icon: Icons.check_circle_outline),
    TableAction(id: 'previewPdf', label: 'Preview PDF', icon: Icons.preview),
    TableAction(id: 'generatePdf', label: 'Generate PDF', icon: Icons.picture_as_pdf_outlined),
  ],
);

Widget salaryStructuresScreen({String active = 'Salary Structures'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'salary_structures',
  idField: 'salaryStructureId',
  emptyMessage: 'No salary structures configured yet',
  columns: const ['Salary Structure Id', 'Employee Name', 'Role', 'Base Salary', 'Status'],
  fields: salaryStructureFields,
);

Widget payrollRecordsScreen({String active = 'Payroll', bool autoOpenAdd = false}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'payroll_records',
  idField: 'payrollId',
  emptyMessage: 'No payroll records generated yet',
  columns: const ['Payroll Id', 'Employee Name', 'Role', 'Month', 'Year', 'Net Payable', 'Payment Status'],
  fields: payrollFields,
  autoOpenAdd: autoOpenAdd,
  extraActions: const [
    TableAction(id: 'previewPdf', label: 'Preview Payslip', icon: Icons.preview),
    TableAction(id: 'generatePdf', label: 'Generate Payslip', icon: Icons.picture_as_pdf_outlined),
  ],
);

Widget myPayslipsScreen({String active = 'My Payslips'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'payroll_records',
  idField: 'payrollId',
  emptyMessage: 'No payslips generated yet',
  columns: const ['Payroll Id', 'Employee Name', 'Month', 'Year', 'Net Payable', 'Payment Status'],
  fields: payrollFields,
  queryBuilder: (q, auth) => q.where('employeeId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
  canEdit: false,
  canDelete: false,
  extraActions: const [
    TableAction(id: 'previewPdf', label: 'Preview Payslip', icon: Icons.preview),
  ],
);
Widget receiptsScreen({String active = 'Receipts'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'receipts',
  idField: 'receiptId',
  emptyMessage: 'No receipts generated yet',
  columns: const ['Receipt Id', 'Invoice Id', 'Corporate Name', 'Amount Paid', 'Status'],
  fields: const [
    FieldSpec('invoiceId', 'Invoice', requiredField: true, lookupCollection: 'invoices', lookupIdField: 'invoiceId', lookupLabelFields: ['corporateName', 'totalAmount'], lookupFill: {'corporateId': 'corporateId', 'corporateName': 'corporateName', 'amountPaid': 'totalAmount'}),
    FieldSpec('corporateId', 'Corporate', lookupCollection: 'corporates', lookupIdField: 'corporateId', lookupLabelFields: ['companyName'], lookupFill: {'corporateName': 'companyName'}),
    FieldSpec('corporateName', 'Corporate Name', readOnly: true),
    FieldSpec('amountPaid', 'Amount Paid', numeric: true),
    FieldSpec('paymentMode', 'Payment Mode'),
    FieldSpec('receiptPdfUrl', 'Receipt PDF URL', fileUpload: true),
    FieldSpec('status', 'Status', options: ['Generated', 'Cancelled']),
  ],
);

Widget documentsScreen({String active = 'Documents'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'documents',
  idField: 'documentId',
  emptyMessage: 'No documents generated yet',
  columns: const ['Document Id', 'Type', 'Title', 'Status'],
  fields: documentFields,
  extraActions: const [TableAction(id: 'previewPdf', label: 'Preview PDF', icon: Icons.preview), TableAction(id: 'generatePdf', label: 'Regenerate PDF', icon: Icons.picture_as_pdf_outlined)],
);

Widget myLeaveBalanceScreen({String active = 'My Leave Balance'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'leave_balances',
  idField: 'employeeId',
  emptyMessage: 'No leave records found',
  columns: const ['Employee Id', 'Employee Name', 'Available Leaves', 'Used Leaves', 'Carried Forward Leaves', 'Cycle Month Count'],
  fields: const [
    FieldSpec('employeeName', 'Employee Name', readOnly: true),
    FieldSpec('currentMonth', 'Current Month', numeric: true),
    FieldSpec('currentYear', 'Current Year', numeric: true),
    FieldSpec('availableLeaves', 'Available Leaves', numeric: true),
    FieldSpec('usedLeaves', 'Used Leaves', numeric: true),
    FieldSpec('carriedForwardLeaves', 'Carried Forward Leaves', numeric: true),
    FieldSpec('cycleMonthCount', 'Cycle Month Count', numeric: true),
  ],
  queryBuilder: (q, auth) => q.where('employeeId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
  canEdit: false,
  canDelete: false,
);

Widget myLeaveHistoryScreen({String active = 'My Leave History', bool autoOpenAdd = false}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'leaves',
  idField: 'leaveId',
  emptyMessage: 'No leave records found',
  columns: const ['Leave Id', 'Employee Name', 'Role', 'Leave Type', 'Number Of Days', 'Status'],
  fields: leaveFields,
  queryBuilder: (q, auth) => q.where('employeeId', isEqualTo: auth.appUser?.linkedId ?? ''),
  autoOpenAdd: autoOpenAdd,
  canDelete: false,
  extraActions: const [TableAction(id: 'cancelLeave', label: 'Cancel Pending', icon: Icons.cancel_outlined)],
);
Widget leavesScreen({String active = 'Leave Applications'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'leaves',
  idField: 'leaveId',
  emptyMessage: 'No leave records found',
  columns: const ['Leave Id', 'Employee Name', 'Role', 'Leave Type', 'Number Of Days', 'Status'],
  fields: leaveFields,
  extraActions: const [
    TableAction(id: 'approveLeave', label: 'Approve', icon: Icons.check_circle_outline),
    TableAction(id: 'rejectLeave', label: 'Reject', icon: Icons.cancel_outlined),
    TableAction(id: 'previewPdf', label: 'Preview Report', icon: Icons.preview),
    TableAction(id: 'generatePdf', label: 'Generate Report', icon: Icons.picture_as_pdf_outlined),
  ],
);

Widget pendingLeavesScreen() => ManagementScreen(
  title: 'Pending Leaves',
  active: 'Pending Leaves',
  collection: 'leaves',
  idField: 'leaveId',
  emptyMessage: 'No leave records found',
  columns: const ['Leave Id', 'Employee Name', 'Role', 'Leave Type', 'Number Of Days', 'Status'],
  fields: leaveFields,
  queryBuilder: (q, auth) => q.where('status', isEqualTo: 'Pending'),
  canAdd: false,
  canDelete: false,
  extraActions: const [
    TableAction(id: 'approveLeave', label: 'Approve', icon: Icons.check_circle_outline),
    TableAction(id: 'rejectLeave', label: 'Reject', icon: Icons.cancel_outlined),
    TableAction(id: 'previewPdf', label: 'Preview Report', icon: Icons.preview),
  ],
);

Widget approvedLeavesScreen() => ManagementScreen(
  title: 'Approved Leaves',
  active: 'Approved Leaves',
  collection: 'leaves',
  idField: 'leaveId',
  emptyMessage: 'No leave records found',
  columns: const ['Leave Id', 'Employee Name', 'Role', 'Leave Type', 'Number Of Days', 'Status'],
  fields: leaveFields,
  queryBuilder: (q, auth) => q.where('status', isEqualTo: 'Approved'),
  canAdd: false,
  canEdit: false,
  canDelete: false,
  extraActions: const [TableAction(id: 'previewPdf', label: 'Preview Report', icon: Icons.preview)],
);

Widget rejectedLeavesScreen() => ManagementScreen(
  title: 'Rejected Leaves',
  active: 'Rejected Leaves',
  collection: 'leaves',
  idField: 'leaveId',
  emptyMessage: 'No leave records found',
  columns: const ['Leave Id', 'Employee Name', 'Role', 'Leave Type', 'Number Of Days', 'Status'],
  fields: leaveFields,
  queryBuilder: (q, auth) => q.where('status', isEqualTo: 'Rejected'),
  canAdd: false,
  canEdit: false,
  canDelete: false,
  extraActions: const [TableAction(id: 'previewPdf', label: 'Preview Report', icon: Icons.preview)],
);

Widget ppoOffersScreen({String active = 'PPO Offers'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'ppo_offers',
  idField: 'offerId',
  emptyMessage: 'No PPO offers issued yet',
  columns: const ['Offer Id', 'Student Name', 'Company Name', 'Role Offered', 'Status'],
  fields: ppoFields,
  extraActions: const [TableAction(id: 'previewPdf', label: 'Preview Offer Letter', icon: Icons.preview), TableAction(id: 'generatePdf', label: 'Generate Offer Letter', icon: Icons.picture_as_pdf_outlined)],
);

Widget usersSettingsScreen() => ManagementScreen(
  title: 'Settings',
  active: 'Settings',
  collection: 'users',
  idField: 'uid',
  emptyMessage: 'No users found',
  columns: const ['Uid', 'Name', 'Email', 'Role', 'Status'],
  fields: const [
    FieldSpec('uid', 'UID', requiredField: true),
    FieldSpec('name', 'Name', requiredField: true),
    FieldSpec('email', 'Email', requiredField: true),
    FieldSpec('role', 'Role', options: ['admin', 'student', 'corporate', 'mentor', 'finance', 'employee']),
    FieldSpec('linkedId', 'Linked ID'),
    FieldSpec('status', 'Status', options: ['active', 'inactive']),
  ],
);

Widget studentExploreSprintsScreen() => ManagementScreen(
  title: 'Explore Sprints',
  active: 'Explore Sprints',
  collection: 'sprints',
  idField: 'sprintId',
  emptyMessage: 'No sprints created yet',
  columns: const ['Sprint Id', 'Title', 'Corporate Name', 'Domain', 'Status'],
  fields: sprintFields,
  queryBuilder: (q, auth) => q.where('status', isEqualTo: 'Open'),
  canAdd: false,
  canEdit: false,
  canDelete: false,
  extraActions: const [TableAction(id: 'applySprint', label: 'Apply to Sprint', icon: Icons.assignment_add)],
);

Widget studentApplicationsScreen({bool autoOpenAdd = false}) => ManagementScreen(
  title: 'My Applications',
  active: 'My Applications',
  collection: 'applications',
  idField: 'applicationId',
  emptyMessage: 'No applications received yet',
  columns: const ['Application Id', 'Student Name', 'Sprint Title', 'Screening Status', 'Shortlist Status', 'Final Status'],
  fields: applicationFields,
  queryBuilder: (q, auth) => q.where('studentId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: true,
  canEdit: true,
  canDelete: false,
  autoOpenAdd: autoOpenAdd,
);

Widget studentReadinessScreen() => ManagementScreen(
  title: 'Readiness Score',
  active: 'Readiness Score',
  collection: 'readiness_scores',
  idField: 'scoreId',
  emptyMessage: 'No readiness scores found',
  columns: const ['Score Id', 'Student Id', 'Sprint Id', 'Overall Score', 'Level'],
  fields: readinessFields,
  queryBuilder: (q, auth) => q.where('studentId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
  canEdit: false,
  canDelete: false,
);

Widget studentCertificatesScreen() => ManagementScreen(
  title: 'Certificates',
  active: 'Certificates',
  collection: 'documents',
  idField: 'documentId',
  emptyMessage: 'No documents generated yet',
  columns: const ['Document Id', 'Type', 'Title', 'Status'],
  fields: documentFields,
  queryBuilder: (q, auth) => q.where('studentId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
  canEdit: false,
  canDelete: false,
  extraActions: const [TableAction(id: 'generatePdf', label: 'Generate PDF', icon: Icons.picture_as_pdf_outlined)],
);

Widget studentPpoScreen() => ManagementScreen(
  title: 'PPO Status',
  active: 'PPO Status',
  collection: 'ppo_offers',
  idField: 'offerId',
  emptyMessage: 'No PPO offers issued yet',
  columns: const ['Offer Id', 'Student Name', 'Company Name', 'Role Offered', 'Status'],
  fields: ppoFields,
  queryBuilder: (q, auth) => q.where('studentId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
  canEdit: false,
  canDelete: false,
);

Widget studentProfileScreen() => ManagementScreen(
  title: 'Profile',
  active: 'Profile',
  collection: 'students',
  idField: 'studentId',
  emptyMessage: 'No students added yet',
  columns: const ['Student Id', 'Name', 'Email', 'College', 'Branch', 'Year', 'Status', 'Account Status'],
  fields: studentFields,
  queryBuilder: (q, auth) => q.where('studentId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
  canEdit: true,
  canDelete: false,
);

Widget notificationsScreen({String active = 'Notifications'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'notifications',
  idField: 'notificationId',
  emptyMessage: 'No notifications found',
  columns: const ['Notification Id', 'Title', 'Type', 'Read'],
  fields: notificationFields,
  queryBuilder: (q, auth) => auth.appUser?.role == 'admin' ? q : q.where('linkedId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
  canEdit: true,
  canDelete: false,
  extraActions: const [
    TableAction(id: 'markNotificationRead', label: 'Mark as Read', icon: Icons.done_all),
    TableAction(id: 'markAllNotificationsRead', label: 'Mark All Read', icon: Icons.mark_email_read_outlined),
  ],
);

Widget corporateSprintsScreen({bool autoOpenAdd = false}) => ManagementScreen(
  title: 'My Sprints',
  active: 'My Sprints',
  collection: 'sprints',
  idField: 'sprintId',
  emptyMessage: 'No sprints created yet',
  columns: const ['Sprint Id', 'Title', 'Corporate Name', 'Domain', 'Status'],
  fields: sprintFields,
  queryBuilder: (q, auth) => q.where('corporateId', isEqualTo: auth.appUser?.linkedId ?? ''),
  autoOpenAdd: autoOpenAdd,
);

Widget corporateApplicantsScreen({String active = 'Applicants'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'applications',
  idField: 'applicationId',
  emptyMessage: 'No applications received yet',
  columns: const ['Application Id', 'Student Name', 'Sprint Title', 'Screening Status', 'Shortlist Status', 'Final Status'],
  fields: applicationFields,
  queryBuilder: (q, auth) => q.where('corporateId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
  extraActions: const [
    TableAction(id: 'shortlistApplication', label: 'Shortlist', icon: Icons.playlist_add_check),
    TableAction(id: 'rejectApplication', label: 'Reject', icon: Icons.cancel_outlined),
    TableAction(id: 'selectApplication', label: 'Select', icon: Icons.check_circle_outline),
    TableAction(id: 'completeApplication', label: 'Complete', icon: Icons.done_all),
  ],
);

Widget corporateShortlistedScreen() => ManagementScreen(
  title: 'Shortlisted Candidates',
  active: 'Shortlisted Candidates',
  collection: 'applications',
  idField: 'applicationId',
  emptyMessage: 'No applications received yet',
  columns: const ['Application Id', 'Student Name', 'Sprint Title', 'Screening Status', 'Shortlist Status', 'Final Status'],
  fields: applicationFields,
  queryBuilder: (q, auth) => q.where('corporateId', isEqualTo: auth.appUser?.linkedId ?? '').where('shortlistStatus', isEqualTo: 'Shortlisted'),
  canAdd: false,
  extraActions: const [
    TableAction(id: 'shortlistApplication', label: 'Shortlist', icon: Icons.playlist_add_check),
    TableAction(id: 'rejectApplication', label: 'Reject', icon: Icons.cancel_outlined),
    TableAction(id: 'selectApplication', label: 'Select', icon: Icons.check_circle_outline),
    TableAction(id: 'completeApplication', label: 'Complete', icon: Icons.done_all),
  ],
);

Widget corporatePpoScreen() => ManagementScreen(
  title: 'PPO Offers',
  active: 'PPO Offers',
  collection: 'ppo_offers',
  idField: 'offerId',
  emptyMessage: 'No PPO offers issued yet',
  columns: const ['Offer Id', 'Student Name', 'Company Name', 'Role Offered', 'Status'],
  fields: ppoFields,
  queryBuilder: (q, auth) => q.where('corporateId', isEqualTo: auth.appUser?.linkedId ?? ''),
);

Widget corporateInvoicesScreen() => ManagementScreen(
  title: 'Invoices',
  active: 'Invoices',
  collection: 'invoices',
  idField: 'invoiceId',
  emptyMessage: 'No invoices generated yet',
  columns: const ['Invoice Id', 'Corporate Name', 'Service Name', 'Total Amount', 'Payment Status'],
  fields: invoiceFields,
  queryBuilder: (q, auth) => q.where('corporateId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
  canEdit: false,
  canDelete: false,
  extraActions: const [TableAction(id: 'generatePdf', label: 'Generate PDF', icon: Icons.picture_as_pdf_outlined)],
);

Widget corporateProfileScreen() => ManagementScreen(
  title: 'Company Profile',
  active: 'Company Profile',
  collection: 'corporates',
  idField: 'corporateId',
  emptyMessage: 'No corporates added yet',
  columns: const ['Corporate Id', 'Company Name', 'Industry', 'Contact Person', 'Email', 'Payment Status', 'Status', 'Account Status'],
  fields: corporateFields,
  queryBuilder: (q, auth) => q.where('corporateId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
  canDelete: false,
);

Widget mentorSprintsScreen() => ManagementScreen(
  title: 'Assigned Sprints',
  active: 'Assigned Sprints',
  collection: 'sprints',
  idField: 'sprintId',
  emptyMessage: 'No sprints created yet',
  columns: const ['Sprint Id', 'Title', 'Corporate Name', 'Domain', 'Status'],
  fields: sprintFields,
  queryBuilder: (q, auth) => q.where('mentorId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
);

Widget mentorEvaluationsScreen() => ManagementScreen(
  title: 'Evaluations',
  active: 'Evaluations',
  collection: 'evaluations',
  idField: 'evaluationId',
  emptyMessage: 'No evaluations found',
  columns: const ['Evaluation Id', 'Student Id', 'Sprint Id', 'Mentor Id', 'Overall Score'],
  fields: evaluationFields,
  queryBuilder: (q, auth) => q.where('mentorId', isEqualTo: auth.appUser?.linkedId ?? ''),
);

Widget mentorLeavesScreen({String active = 'My Leave History', bool autoOpenAdd = false}) => myLeaveHistoryScreen(active: active, autoOpenAdd: autoOpenAdd);

Widget employeeProfileScreen() => ManagementScreen(
  title: 'Profile',
  active: 'Profile',
  collection: 'employees',
  idField: 'employeeId',
  emptyMessage: 'No employees added yet',
  columns: const ['Employee Id', 'Name', 'Email', 'Department', 'Designation', 'Role', 'Status', 'Account Status'],
  fields: employeeFields,
  queryBuilder: (q, auth) => q.where('employeeId', isEqualTo: auth.appUser?.linkedId ?? ''),
  canAdd: false,
  canDelete: false,
);

Widget employeeLeaveBalanceScreen() => myLeaveBalanceScreen();

Widget employeeLeaveHistoryScreen({String active = 'My Leave History', bool autoOpenAdd = false}) => myLeaveHistoryScreen(active: active, autoOpenAdd: autoOpenAdd);




Widget auditLogsScreen({String active = 'Reports'}) => ManagementScreen(
  title: active,
  active: active,
  collection: 'audit_logs',
  idField: '_docId',
  emptyMessage: 'No audit logs found',
  columns: const ['Action', 'Module', 'Record Id', 'Performed By Name'],
  fields: const [
    FieldSpec('action', 'Action'),
    FieldSpec('module', 'Module'),
    FieldSpec('recordId', 'Record ID'),
    FieldSpec('performedByUid', 'Performed By UID'),
    FieldSpec('performedByName', 'Performed By Name'),
  ],
  canAdd: false,
  canEdit: false,
  canDelete: false,
);








Widget mentorLeaveBalanceScreen() => myLeaveBalanceScreen();
Widget financeLeaveBalanceScreen() => myLeaveBalanceScreen();
Widget financeLeaveHistoryScreen({String active = 'My Leave History', bool autoOpenAdd = false}) => myLeaveHistoryScreen(active: active, autoOpenAdd: autoOpenAdd);

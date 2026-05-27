class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const missingRole = '/missing-role';
  static const admin = '/admin';
  static const student = '/student';
  static const corporate = '/corporate';
  static const mentor = '/mentor';
  static const finance = '/finance';
  static const employee = '/employee';
  static const adminProfile = '/admin/profile';

  static const students = '/students';
  static const employees = '/employees';
  static const corporates = '/corporates';
  static const mentors = '/mentors';
  static const sprints = '/sprints';
  static const applications = '/applications';
  static const attendance = '/attendance';
  static const readiness = '/readiness';
  static const ppoOffers = '/ppo-offers';
  static const invoices = '/invoices';
  static const receipts = '/receipts';
  static const documents = '/documents';
  static const leaves = '/leaves';
  static const leavesPending = '/leaves/pending';
  static const leavesApproved = '/leaves/approved';
  static const leavesRejected = '/leaves/rejected';
  static const payroll = '/payroll';
  static const salaryStructures = '/salary-structures';
  static const reports = '/reports';
  static const settings = '/settings';
  static const notifications = '/notifications';
  static const userSetup = '/settings/user-setup';

  static const studentExploreSprints = '/student/explore-sprints';
  static const studentApplications = '/student/applications';
  static const studentAttendance = '/student/attendance';
  static const studentReadiness = '/student/readiness';
  static const studentCertificates = '/student/certificates';
  static const studentPpo = '/student/ppo';
  static const studentProfile = '/student/profile';
  static const studentNotifications = '/student/notifications';

  static const corporateSprints = '/corporate/sprints';
  static const corporateTalentPool = '/corporate/talent-pool';
  static const corporateApplicants = '/corporate/applicants';
  static const corporateShortlisted = '/corporate/shortlisted';
  static const corporateAttendance = '/corporate/attendance';
  static const corporatePpo = '/corporate/ppo';
  static const corporateInvoices = '/corporate/invoices';
  static const corporateReports = '/corporate/reports';
  static const corporateProfile = '/corporate/profile';

  static const mentorSprints = '/mentor/sprints';
  static const mentorSubmissions = '/mentor/submissions';
  static const mentorEvaluations = '/mentor/evaluations';
  static const mentorAttendance = '/mentor/attendance';
  static const mentorReadinessReports = '/mentor/readiness-reports';
  static const mentorCertificates = '/mentor/certificates';
  static const mentorApplyLeave = '/mentor/apply-leave';
  static const mentorLeaveBalance = '/mentor/leave-balance';
  static const mentorLeaveHistory = '/mentor/leave-history';
  static const mentorPayslips = '/mentor/payslips';
  static const mentorLeaves = '/mentor/leaves';
  static const mentorProfile = '/mentor/profile';

  static const financeProfile = '/finance/profile';
  static const financeAttendance = '/finance/attendance';
  static const financeApplyLeave = '/finance/apply-leave';
  static const financeLeaveBalance = '/finance/leave-balance';
  static const financeLeaveHistory = '/finance/leave-history';
  static const financePayroll = '/finance/payroll';
  static const financeSalaryStructures = '/finance/salary-structures';
  static const financePayslips = '/finance/payslips';
  static const financePayments = '/finance/payments';
  static const financeReceipts = '/finance/receipts';
  static const financeRevenueReports = '/finance/revenue-reports';
  static const financeDocuments = '/finance/documents';

  static const employeeProfile = '/employee/profile';
  static const employeeAttendance = '/employee/attendance';
  static const employeeApplyLeave = '/employee/apply-leave';
  static const employeeLeaveBalance = '/employee/leave-balance';
  static const employeeLeaveHistory = '/employee/leave-history';
  static const employeePayslips = '/employee/payslips';
  static const employeeNotifications = '/employee/notifications';

  static String dashboardForRole(String role) => switch (role) {
    'admin' => admin,
    'student' => student,
    'corporate' => corporate,
    'mentor' => mentor,
    'finance' => finance,
    'employee' => employee,
    _ => missingRole,
  };
}












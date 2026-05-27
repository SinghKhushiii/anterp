class AppStrings {
  static const appName = 'AntERP';
  static const brandLine = 'AntBox Talent Operations ERP';
  static const loginTagline = 'Manage talent, sprints, documents, leaves, and operations in one place.';

  static const roles = ['admin', 'student', 'corporate', 'mentor', 'finance', 'employee'];
  static const adminModules = ['Dashboard','Profile','Students','Employees','Corporates','Career Sprints','Applications','Attendance','Readiness Engine','Mentors','PPO Offers','Leave Applications','Pending Leaves','Approved Leaves','Rejected Leaves','Documents','Invoices','Payroll','Salary Structures','Reports','Settings'];
  static const studentModules = ['Dashboard','Explore Sprints','My Applications','My Attendance','Readiness Score','Certificates','PPO Status','Profile','Notifications'];
  static const corporateModules = ['Dashboard','My Sprints','Talent Pool','Applicants','Shortlisted Candidates','My Attendance','PPO Offers','Invoices','Reports','Company Profile'];
  static const mentorModules = ['Dashboard','Profile','Assigned Sprints','Student Submissions','Evaluations','My Attendance','Apply Leave','My Leave Balance','My Leave History','My Payslips','Readiness Reports','Certificates'];
  static const financeModules = ['Dashboard','Profile','My Attendance','Apply Leave','My Leave Balance','My Leave History','Payroll','Salary Structures','My Payslips','Invoices','Payments','Receipts','Revenue Reports','Documents'];
  static const employeeModules = ['Dashboard','Profile','My Attendance','Apply Leave','My Leave Balance','My Leave History','My Payslips','Notifications'];

  static List<String> modulesForRole(String role) => switch (role) {
    'admin' => adminModules,
    'student' => studentModules,
    'corporate' => corporateModules,
    'mentor' => mentorModules,
    'finance' => financeModules,
    'employee' => employeeModules,
    _ => const [],
  };
}













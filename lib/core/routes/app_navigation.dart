import 'package:flutter/material.dart';
import 'app_routes.dart';

class AppNavigation {
  static String? routeFor(String role, String module) {
    final key = '$role::$module';
    return _routes[key];
  }

  static void goTo(BuildContext context, String role, String module) {
    final route = routeFor(role, module);
    if (route == null) return;
    final current = ModalRoute.of(context)?.settings.name;
    if (current == route) return;
    Navigator.of(context).pushReplacementNamed(route);
  }

  static const Map<String, String> _routes = {
    'admin::Dashboard': AppRoutes.admin,
    'admin::Profile': AppRoutes.adminProfile,
    'admin::Students': AppRoutes.students,
    'admin::Employees': AppRoutes.employees,
    'admin::Corporates': AppRoutes.corporates,
    'admin::Career Sprints': AppRoutes.sprints,
    'admin::Applications': AppRoutes.applications,
    'admin::Attendance': AppRoutes.attendance,
    'admin::Readiness Engine': AppRoutes.readiness,
    'admin::Mentors': AppRoutes.mentors,
    'admin::PPO Offers': AppRoutes.ppoOffers,
    'admin::Leave Applications': AppRoutes.leaves,
    'admin::Pending Leaves': AppRoutes.leavesPending,
    'admin::Approved Leaves': AppRoutes.leavesApproved,
    'admin::Rejected Leaves': AppRoutes.leavesRejected,
    'admin::Documents': AppRoutes.documents,
    'admin::Invoices': AppRoutes.invoices,
    'admin::Payroll': AppRoutes.payroll,
    'admin::Salary Structures': AppRoutes.salaryStructures,
    'admin::Reports': AppRoutes.reports,
    'admin::Settings': AppRoutes.settings,

    'student::Dashboard': AppRoutes.student,
    'student::Explore Sprints': AppRoutes.studentExploreSprints,
    'student::My Applications': AppRoutes.studentApplications,
    'student::My Attendance': AppRoutes.studentAttendance,
    'student::Readiness Score': AppRoutes.studentReadiness,
    'student::Certificates': AppRoutes.studentCertificates,
    'student::PPO Status': AppRoutes.studentPpo,
    'student::Profile': AppRoutes.studentProfile,
    'student::Notifications': AppRoutes.studentNotifications,

    'corporate::Dashboard': AppRoutes.corporate,
    'corporate::My Sprints': AppRoutes.corporateSprints,
    'corporate::Talent Pool': AppRoutes.corporateTalentPool,
    'corporate::Applicants': AppRoutes.corporateApplicants,
    'corporate::Shortlisted Candidates': AppRoutes.corporateShortlisted,
    'corporate::My Attendance': AppRoutes.corporateAttendance,
    'corporate::PPO Offers': AppRoutes.corporatePpo,
    'corporate::Invoices': AppRoutes.corporateInvoices,
    'corporate::Reports': AppRoutes.corporateReports,
    'corporate::Company Profile': AppRoutes.corporateProfile,

    'mentor::Dashboard': AppRoutes.mentor,
    'mentor::Profile': AppRoutes.mentorProfile,
    'mentor::Assigned Sprints': AppRoutes.mentorSprints,
    'mentor::Student Submissions': AppRoutes.mentorSubmissions,
    'mentor::Evaluations': AppRoutes.mentorEvaluations,
    'mentor::My Attendance': AppRoutes.mentorAttendance,
    'mentor::Apply Leave': AppRoutes.mentorApplyLeave,
    'mentor::My Leave Balance': AppRoutes.mentorLeaveBalance,
    'mentor::My Leave History': AppRoutes.mentorLeaveHistory,
    'mentor::My Payslips': AppRoutes.mentorPayslips,
    'mentor::Readiness Reports': AppRoutes.mentorReadinessReports,
    'mentor::Certificates': AppRoutes.mentorCertificates,

    'finance::Dashboard': AppRoutes.finance,
    'finance::Profile': AppRoutes.financeProfile,
    'finance::My Attendance': AppRoutes.financeAttendance,
    'finance::Apply Leave': AppRoutes.financeApplyLeave,
    'finance::My Leave Balance': AppRoutes.financeLeaveBalance,
    'finance::My Leave History': AppRoutes.financeLeaveHistory,
    'finance::Payroll': AppRoutes.financePayroll,
    'finance::Salary Structures': AppRoutes.financeSalaryStructures,
    'finance::My Payslips': AppRoutes.financePayslips,
    'finance::Invoices': AppRoutes.invoices,
    'finance::Payments': AppRoutes.financePayments,
    'finance::Receipts': AppRoutes.financeReceipts,
    'finance::Revenue Reports': AppRoutes.financeRevenueReports,
    'finance::Documents': AppRoutes.financeDocuments,

    'employee::Dashboard': AppRoutes.employee,
    'employee::Profile': AppRoutes.employeeProfile,
    'employee::My Attendance': AppRoutes.employeeAttendance,
    'employee::Apply Leave': AppRoutes.employeeApplyLeave,
    'employee::My Leave Balance': AppRoutes.employeeLeaveBalance,
    'employee::My Leave History': AppRoutes.employeeLeaveHistory,
    'employee::My Payslips': AppRoutes.employeePayslips,
    'employee::Notifications': AppRoutes.employeeNotifications,
  };
}








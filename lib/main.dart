import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/routes/app_routes.dart';
import 'core/routes/route_guard.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'providers/application_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/corporate_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/document_provider.dart';
import 'providers/employee_provider.dart';
import 'providers/leave_provider.dart';
import 'providers/sprint_provider.dart';
import 'providers/student_provider.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/reports_screen.dart';
import 'screens/admin/user_setup_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/corporate/corporate_dashboard_screen.dart';
import 'screens/employee/employee_dashboard_screen.dart';
import 'screens/finance/finance_dashboard_screen.dart';
import 'screens/mentor/mentor_dashboard_screen.dart';
import 'screens/shared/missing_role_screen.dart';
import 'screens/shared/module_screens.dart';
import 'screens/shared/self_profile_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/student/student_dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AntErpApp());
}

class AntErpApp extends StatelessWidget {
  const AntErpApp({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => DashboardProvider()),
          ChangeNotifierProvider(create: (_) => StudentProvider()),
          ChangeNotifierProvider(create: (_) => EmployeeProvider()),
          ChangeNotifierProvider(create: (_) => CorporateProvider()),
          ChangeNotifierProvider(create: (_) => SprintProvider()),
          ChangeNotifierProvider(create: (_) => ApplicationProvider()),
          ChangeNotifierProvider(create: (_) => DocumentProvider()),
          ChangeNotifierProvider(create: (_) => LeaveProvider()),
        ],
        child: MaterialApp(
          title: 'AntERP',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          initialRoute: AppRoutes.splash,
          onGenerateRoute: _generateRoute,
        ),
      );

  Route<dynamic> _generateRoute(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? AppRoutes.splash);
    final path = uri.path;
    final autoAdd = uri.queryParameters['add'] == '1';

    Widget page;
    switch (path) {
      case AppRoutes.splash:
        page = const SplashScreen();
      case AppRoutes.login:
        page = const LoginScreen();
      case AppRoutes.signup:
        page = const SignupScreen();
      case AppRoutes.missingRole:
        page = const MissingRoleScreen();
      case AppRoutes.admin:
        page = const RouteGuard(allowedRoles: ['admin'], child: AdminDashboardScreen());
      case AppRoutes.adminProfile:
        page = const RouteGuard(allowedRoles: ['admin'], child: SelfProfileScreen());
      case AppRoutes.student:
        page = const RouteGuard(allowedRoles: ['student'], child: StudentDashboardScreen());
      case AppRoutes.corporate:
        page = const RouteGuard(allowedRoles: ['corporate'], child: CorporateDashboardScreen());
      case AppRoutes.mentor:
        page = const RouteGuard(allowedRoles: ['mentor'], child: MentorDashboardScreen());
      case AppRoutes.finance:
        page = const RouteGuard(allowedRoles: ['finance'], child: FinanceDashboardScreen());
      case AppRoutes.employee:
        page = const RouteGuard(allowedRoles: ['employee'], child: EmployeeDashboardScreen());

      case AppRoutes.students:
        page = RouteGuard(allowedRoles: const ['admin'], child: studentsScreen(autoOpenAdd: autoAdd));
      case AppRoutes.employees:
        page = RouteGuard(allowedRoles: const ['admin'], child: employeesScreen(autoOpenAdd: autoAdd));
      case AppRoutes.corporates:
        page = RouteGuard(allowedRoles: const ['admin'], child: corporatesScreen(autoOpenAdd: autoAdd));
      case AppRoutes.mentors:
        page = RouteGuard(allowedRoles: const ['admin'], child: mentorsScreen());
      case AppRoutes.sprints:
        page = RouteGuard(allowedRoles: const ['admin', 'corporate', 'mentor', 'student'], child: sprintsScreen(autoOpenAdd: autoAdd));
      case AppRoutes.applications:
        page = RouteGuard(allowedRoles: const ['admin', 'corporate', 'student'], child: applicationsScreen());
      case AppRoutes.attendance:
        page = RouteGuard(allowedRoles: const ['admin'], child: attendanceScreen());
      case AppRoutes.readiness:
        page = RouteGuard(allowedRoles: const ['admin', 'mentor'], child: readinessScreen());
      case AppRoutes.ppoOffers:
        page = RouteGuard(allowedRoles: const ['admin', 'corporate', 'finance'], child: ppoOffersScreen());
      case AppRoutes.invoices:
        page = RouteGuard(allowedRoles: const ['admin', 'finance', 'corporate'], child: invoicesScreen(autoOpenAdd: autoAdd));
      case AppRoutes.receipts:
        page = RouteGuard(allowedRoles: const ['admin', 'finance'], child: receiptsScreen());
      case AppRoutes.documents:
        page = RouteGuard(allowedRoles: const ['admin', 'finance', 'mentor', 'student'], child: documentsScreen());
      case AppRoutes.leaves:
        page = RouteGuard(allowedRoles: const ['admin'], child: leavesScreen());
      case AppRoutes.leavesPending:
        page = RouteGuard(allowedRoles: const ['admin'], child: pendingLeavesScreen());
      case AppRoutes.leavesApproved:
        page = RouteGuard(allowedRoles: const ['admin'], child: approvedLeavesScreen());
      case AppRoutes.leavesRejected:
        page = RouteGuard(allowedRoles: const ['admin'], child: rejectedLeavesScreen());
      case AppRoutes.payroll:
        page = RouteGuard(allowedRoles: const ['admin', 'finance'], child: payrollRecordsScreen(autoOpenAdd: autoAdd));
      case AppRoutes.salaryStructures:
        page = RouteGuard(allowedRoles: const ['admin', 'finance'], child: salaryStructuresScreen());
      case AppRoutes.reports:
        page = const RouteGuard(allowedRoles: ['admin'], child: ReportsScreen());
      case AppRoutes.notifications:
        page = RouteGuard(allowedRoles: const ['admin', 'student', 'corporate', 'mentor', 'finance', 'employee'], child: notificationsScreen());
      case AppRoutes.settings:
        page = const RouteGuard(allowedRoles: ['admin'], child: UserSetupScreen());
      case AppRoutes.userSetup:
        page = const RouteGuard(allowedRoles: ['admin'], child: UserSetupScreen());

      case AppRoutes.studentExploreSprints:
        page = RouteGuard(allowedRoles: const ['student'], child: studentExploreSprintsScreen());
      case AppRoutes.studentApplications:
        page = RouteGuard(allowedRoles: const ['student'], child: studentApplicationsScreen(autoOpenAdd: autoAdd));
      case AppRoutes.studentAttendance:
        page = RouteGuard(allowedRoles: const ['student'], child: studentAttendanceScreen(autoOpenAdd: autoAdd));
      case AppRoutes.studentReadiness:
        page = RouteGuard(allowedRoles: const ['student'], child: studentReadinessScreen());
      case AppRoutes.studentCertificates:
        page = RouteGuard(allowedRoles: const ['student'], child: studentCertificatesScreen());
      case AppRoutes.studentPpo:
        page = RouteGuard(allowedRoles: const ['student'], child: studentPpoScreen());
      case AppRoutes.studentProfile:
        page = const RouteGuard(allowedRoles: ['student'], child: SelfProfileScreen());
      case AppRoutes.studentNotifications:
        page = RouteGuard(allowedRoles: const ['student'], child: notificationsScreen());

      case AppRoutes.corporateSprints:
        page = RouteGuard(allowedRoles: const ['corporate'], child: corporateSprintsScreen(autoOpenAdd: autoAdd));
      case AppRoutes.corporateTalentPool:
        page = RouteGuard(allowedRoles: const ['corporate'], child: corporateApplicantsScreen(active: 'Talent Pool'));
      case AppRoutes.corporateApplicants:
        page = RouteGuard(allowedRoles: const ['corporate'], child: corporateApplicantsScreen());
      case AppRoutes.corporateShortlisted:
        page = RouteGuard(allowedRoles: const ['corporate'], child: corporateShortlistedScreen());
      case AppRoutes.corporateAttendance:
        page = RouteGuard(allowedRoles: const ['corporate'], child: corporateAttendanceScreen(autoOpenAdd: autoAdd));
      case AppRoutes.corporatePpo:
        page = RouteGuard(allowedRoles: const ['corporate'], child: corporatePpoScreen());
      case AppRoutes.corporateInvoices:
        page = RouteGuard(allowedRoles: const ['corporate'], child: corporateInvoicesScreen());
      case AppRoutes.corporateReports:
        page = RouteGuard(allowedRoles: const ['corporate'], child: corporateInvoicesScreen());
      case AppRoutes.corporateProfile:
        page = const RouteGuard(allowedRoles: ['corporate'], child: SelfProfileScreen(active: 'Company Profile'));

      case AppRoutes.mentorProfile:
        page = const RouteGuard(allowedRoles: ['mentor'], child: SelfProfileScreen());
      case AppRoutes.mentorSprints:
        page = RouteGuard(allowedRoles: const ['mentor'], child: mentorSprintsScreen());
      case AppRoutes.mentorSubmissions:
        page = RouteGuard(allowedRoles: const ['mentor'], child: applicationsScreen(active: 'Student Submissions'));
      case AppRoutes.mentorEvaluations:
        page = RouteGuard(allowedRoles: const ['mentor'], child: mentorEvaluationsScreen());
      case AppRoutes.mentorAttendance:
        page = RouteGuard(allowedRoles: const ['mentor'], child: mentorAttendanceScreen(autoOpenAdd: autoAdd));
      case AppRoutes.mentorApplyLeave:
        page = RouteGuard(allowedRoles: const ['mentor'], child: mentorLeavesScreen(active: 'Apply Leave', autoOpenAdd: autoAdd));
      case AppRoutes.mentorLeaveBalance:
        page = RouteGuard(allowedRoles: const ['mentor'], child: mentorLeaveBalanceScreen());
      case AppRoutes.mentorLeaveHistory:
        page = RouteGuard(allowedRoles: const ['mentor'], child: mentorLeavesScreen());
      case AppRoutes.mentorPayslips:
        page = RouteGuard(allowedRoles: const ['mentor'], child: myPayslipsScreen());
      case AppRoutes.mentorReadinessReports:
        page = RouteGuard(allowedRoles: const ['mentor'], child: readinessScreen(active: 'Readiness Reports'));
      case AppRoutes.mentorCertificates:
        page = RouteGuard(allowedRoles: const ['mentor'], child: documentsScreen(active: 'Certificates'));
      case AppRoutes.mentorLeaves:
        page = RouteGuard(allowedRoles: const ['mentor'], child: mentorLeavesScreen());

      case AppRoutes.financeProfile:
        page = const RouteGuard(allowedRoles: ['finance'], child: SelfProfileScreen());
      case AppRoutes.financeAttendance:
        page = RouteGuard(allowedRoles: const ['finance'], child: financeAttendanceScreen(autoOpenAdd: autoAdd));
      case AppRoutes.financeApplyLeave:
        page = RouteGuard(allowedRoles: const ['finance'], child: financeLeaveHistoryScreen(active: 'Apply Leave', autoOpenAdd: autoAdd));
      case AppRoutes.financeLeaveBalance:
        page = RouteGuard(allowedRoles: const ['finance'], child: financeLeaveBalanceScreen());
      case AppRoutes.financeLeaveHistory:
        page = RouteGuard(allowedRoles: const ['finance'], child: financeLeaveHistoryScreen());
      case AppRoutes.financePayroll:
        page = RouteGuard(allowedRoles: const ['finance'], child: payrollRecordsScreen(autoOpenAdd: autoAdd));
      case AppRoutes.financeSalaryStructures:
        page = RouteGuard(allowedRoles: const ['finance'], child: salaryStructuresScreen());
      case AppRoutes.financePayslips:
        page = RouteGuard(allowedRoles: const ['finance'], child: myPayslipsScreen());
      case AppRoutes.financePayments:
        page = RouteGuard(allowedRoles: const ['finance'], child: invoicesScreen(active: 'Payments'));
      case AppRoutes.financeReceipts:
        page = RouteGuard(allowedRoles: const ['finance'], child: receiptsScreen());
      case AppRoutes.financeRevenueReports:
        page = RouteGuard(allowedRoles: const ['finance'], child: invoicesScreen(active: 'Revenue Reports'));
      case AppRoutes.financeDocuments:
        page = RouteGuard(allowedRoles: const ['finance'], child: documentsScreen());

      case AppRoutes.employeeProfile:
        page = const RouteGuard(allowedRoles: ['employee'], child: SelfProfileScreen());
      case AppRoutes.employeeAttendance:
        page = RouteGuard(allowedRoles: const ['employee'], child: employeeAttendanceScreen(autoOpenAdd: autoAdd));
      case AppRoutes.employeeApplyLeave:
        page = RouteGuard(allowedRoles: const ['employee'], child: employeeLeaveHistoryScreen(active: 'Apply Leave', autoOpenAdd: autoAdd));
      case AppRoutes.employeeLeaveBalance:
        page = RouteGuard(allowedRoles: const ['employee'], child: employeeLeaveBalanceScreen());
      case AppRoutes.employeeLeaveHistory:
        page = RouteGuard(allowedRoles: const ['employee'], child: employeeLeaveHistoryScreen());
      case AppRoutes.employeePayslips:
        page = RouteGuard(allowedRoles: const ['employee'], child: myPayslipsScreen());
      case AppRoutes.employeeNotifications:
        page = RouteGuard(allowedRoles: const ['employee'], child: notificationsScreen());
      default:
        page = const SplashScreen();
    }
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}












import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../screens/shared/role_data_dashboard.dart';
import '../../widgets/cards/action_card.dart';

class StudentDashboardScreen extends StatelessWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => RoleDataDashboard(
        title: 'Intern Dashboard',
        active: 'Dashboard',
        emptyMessage: 'Student profile not linked yet',
        metricLoaders: {
          'Profile completion': studentProfileCompletion,
          'Readiness score': readinessFor,
          'Available career sprints': (_) => countWhere('sprints', 'status', 'Open'),
          'My applications': (id) => countWhere('applications', 'studentId', id),
          'Attendance records': (id) => countWhere('attendance', 'personId', id),
          'Attendance %': attendancePercentageFor,
          'Certificates': (id) => countWhere('documents', 'studentId', id),
          'PPO status': (id) => countWhere('ppo_offers', 'studentId', id),
        },
        metricRoutes: const {
          'Available career sprints': AppRoutes.studentExploreSprints,
          'My applications': AppRoutes.studentApplications,
          'Attendance records': AppRoutes.studentAttendance,
          'Attendance %': AppRoutes.studentAttendance,
          'Certificates': AppRoutes.studentCertificates,
          'PPO status': AppRoutes.studentPpo,
          'Readiness score': AppRoutes.studentReadiness,
          'Profile completion': AppRoutes.studentProfile,
        },
        actions: [
          ActionCard(title: 'Explore Sprints', icon: Icons.rocket_launch_outlined, onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.studentExploreSprints)),
          ActionCard(title: 'Apply to Sprint', icon: Icons.assignment_add, onTap: () => Navigator.pushReplacementNamed(context, '${AppRoutes.studentApplications}?add=1')),
          ActionCard(title: 'Mark Attendance', icon: Icons.fact_check_outlined, onTap: () => Navigator.pushReplacementNamed(context, '${AppRoutes.studentAttendance}?add=1')),
          ActionCard(title: 'Upload Resume', icon: Icons.upload_file, onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.studentProfile)),
          ActionCard(title: 'View Readiness Report', icon: Icons.analytics_outlined, onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.studentReadiness)),
          ActionCard(title: 'Download Certificate', icon: Icons.download_outlined, onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.studentCertificates)),
        ],
      );
}






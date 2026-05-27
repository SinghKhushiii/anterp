import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../screens/shared/role_data_dashboard.dart';
import '../../widgets/cards/action_card.dart';

class CorporateDashboardScreen extends StatelessWidget {
  const CorporateDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => RoleDataDashboard(
    title: 'Corporate Dashboard',
    active: 'Dashboard',
    emptyMessage: 'Company profile not linked yet',
    metricLoaders: {
      'Company profile': (id) async =>
          await countWhere('corporates', 'corporateId', id) > 0 ? 1 : 0,
      'Active sprints': (id) => countWhere('sprints', 'corporateId', id),
      'Applicants': (id) => countWhere('applications', 'corporateId', id),
      'Attendance records': (id) => countWhere('attendance', 'personId', id),
      'Attendance %': attendancePercentageFor,
      'PPO offers': (id) => countWhere('ppo_offers', 'corporateId', id),
      'Invoices': (id) => countWhere('invoices', 'corporateId', id),
    },
    metricRoutes: const {
      'Attendance records': AppRoutes.corporateAttendance,
      'Attendance %': AppRoutes.corporateAttendance,
    },
    actions: [
      ActionCard(
        title: 'Create Sprint',
        icon: Icons.rocket_launch_outlined,
        onTap: () => Navigator.pushReplacementNamed(
          context,
          '${AppRoutes.corporateSprints}?add=1',
        ),
      ),
      ActionCard(
        title: 'View Applicant',
        icon: Icons.person_search_outlined,
        onTap: () => Navigator.pushReplacementNamed(
          context,
          AppRoutes.corporateApplicants,
        ),
      ),
      ActionCard(
        title: 'Shortlist',
        icon: Icons.check_circle_outline,
        onTap: () => Navigator.pushReplacementNamed(
          context,
          AppRoutes.corporateApplicants,
        ),
      ),
      ActionCard(
        title: 'Reject',
        icon: Icons.cancel_outlined,
        onTap: () => Navigator.pushReplacementNamed(
          context,
          AppRoutes.corporateApplicants,
        ),
      ),
      ActionCard(
        title: 'Mark Attendance',
        icon: Icons.fact_check_outlined,
        onTap: () => Navigator.pushReplacementNamed(
          context,
          '${AppRoutes.corporateAttendance}?add=1',
        ),
      ),
      ActionCard(
        title: 'Issue PPO',
        icon: Icons.workspace_premium_outlined,
        onTap: () =>
            Navigator.pushReplacementNamed(context, AppRoutes.corporatePpo),
      ),
      ActionCard(
        title: 'Download Invoice',
        icon: Icons.download_outlined,
        onTap: () => Navigator.pushReplacementNamed(
          context,
          AppRoutes.corporateInvoices,
        ),
      ),
    ],
  );
}

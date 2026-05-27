import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../screens/shared/role_data_dashboard.dart';
import '../../widgets/cards/action_card.dart';

class EmployeeDashboardScreen extends StatelessWidget {
  const EmployeeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => RoleDataDashboard(
        title: 'Employee Dashboard',
        active: 'Dashboard',
        emptyMessage: 'Employee profile not linked yet',
        metricLoaders: {
          'Employee profile': (id) async => await countWhere('employees', 'employeeId', id) > 0 ? 1 : 0,
          'Available leave balance': (id) => numericFieldForDoc('leave_balances', id, 'availableLeaves'),
          'Used leaves': (id) => numericFieldForDoc('leave_balances', id, 'usedLeaves'),
          'Leave history': (id) => countWhere('leaves', 'employeeId', id),
          'Attendance records': (id) => countWhere('attendance', 'personId', id),
          'Attendance %': attendancePercentageFor,
          'Notifications': (id) => countWhere('notifications', 'linkedId', id),
        },
        metricRoutes: const {
          'Attendance records': AppRoutes.employeeAttendance,
          'Attendance %': AppRoutes.employeeAttendance,
        },
        actions: [
          ActionCard(title: 'Mark Attendance', icon: Icons.fact_check_outlined, onTap: () => Navigator.pushReplacementNamed(context, '${AppRoutes.employeeAttendance}?add=1')),
          ActionCard(title: 'Apply Leave', icon: Icons.event_available_outlined, onTap: () => Navigator.pushReplacementNamed(context, '${AppRoutes.employeeApplyLeave}?add=1')),
          ActionCard(title: 'Cancel Pending Leave', icon: Icons.cancel_outlined, onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.employeeLeaveHistory)),
          ActionCard(title: 'View Leave Status', icon: Icons.history_outlined, onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.employeeLeaveHistory)),
        ],
      );
}




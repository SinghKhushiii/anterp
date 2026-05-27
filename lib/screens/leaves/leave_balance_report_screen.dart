import 'package:flutter/material.dart';
import '../shared/management_screen.dart';

class LeaveBalanceReportScreen extends StatelessWidget {
  const LeaveBalanceReportScreen({super.key});
  @override
  Widget build(BuildContext context) => const ManagementScreen(
    title: 'Leave Balance Report',
    active: 'Leaves',
    collection: 'leave_balances',
    idField: 'employeeId',
    emptyMessage: 'No leave records found',
    columns: ['Employee Id','Employee Name','Available Leaves','Used Leaves','Carried Forward Leaves','Cycle Month Count'],
    fields: [
      FieldSpec('employeeName','Employee Name'),
      FieldSpec('currentMonth','Current Month', numeric:true),
      FieldSpec('currentYear','Current Year', numeric:true),
      FieldSpec('availableLeaves','Available Leaves', numeric:true),
      FieldSpec('usedLeaves','Used Leaves', numeric:true),
      FieldSpec('carriedForwardLeaves','Carried Forward Leaves', numeric:true),
      FieldSpec('cycleMonthCount','Cycle Month Count', numeric:true),
    ],
  );
}



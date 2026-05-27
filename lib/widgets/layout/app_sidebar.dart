import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../common/ant_swarm_background.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key, required this.role, required this.active, required this.onModuleSelected});
  final String role;
  final String active;
  final ValueChanged<String> onModuleSelected;

  @override
  Widget build(BuildContext context) {
    final modules = AppStrings.modulesForRole(role);
    return Container(
      width: 260,
      color: AppColors.primaryDark,
      child: Stack(children: [
        const Positioned.fill(
          child: IgnorePointer(
            child: AntSwarmBackground(count: 42, opacity: 0.82, scale: 0.62, lightOnDark: true),
          ),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(padding: EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('AntERP', style: TextStyle(color: AppColors.accent, fontSize: 26, fontWeight: FontWeight.w900)),
            SizedBox(height: 4),
            Text('AntBox Operations', style: TextStyle(color: AppColors.sidebarMuted)),
          ])),
          Expanded(child: ListView.builder(itemCount: modules.length, itemBuilder: (context, index) {
            final module = modules[index];
            final selected = active == module;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: ListTile(
                dense: true,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                selected: selected,
                selectedTileColor: Colors.white.withValues(alpha: .08),
                leading: Icon(_icon(module), color: selected ? AppColors.accent : AppColors.sidebarMuted, size: 20),
                title: Text(module, style: TextStyle(color: selected ? Colors.white : AppColors.sidebarMuted, fontWeight: selected ? FontWeight.w800 : FontWeight.w500)),
                onTap: () => onModuleSelected(module),
              ),
            );
          })),
        ]),
      ]),
    );
  }

  IconData _icon(String module) {
    final m = module.toLowerCase();
    if (m.contains('student') || m.contains('talent')) return Icons.school_outlined;
    if (m.contains('employee') || m.contains('profile')) return Icons.badge_outlined;
    if (m.contains('corporate') || m.contains('company')) return Icons.business_outlined;
    if (m.contains('sprint')) return Icons.rocket_launch_outlined;
    if (m.contains('application') || m.contains('applicant')) return Icons.assignment_outlined;
    if (m.contains('payroll') || m.contains('salary') || m.contains('payslip')) return Icons.account_balance_wallet_outlined;
    if (m.contains('invoice') || m.contains('payment') || m.contains('receipt') || m.contains('revenue')) return Icons.receipt_long_outlined;
    if (m.contains('attendance')) return Icons.fact_check_outlined;
    if (m.contains('leave')) return Icons.event_available_outlined;
    if (m.contains('document') || m.contains('certificate') || m.contains('report')) return Icons.description_outlined;
    return Icons.dashboard_outlined;
  }
}



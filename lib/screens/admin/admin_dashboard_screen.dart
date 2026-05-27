import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/cards/action_card.dart';
import '../../widgets/cards/metric_card.dart';
import '../../widgets/charts/bar_chart_card.dart';
import '../../widgets/charts/line_chart_card.dart';
import '../../widgets/charts/pie_chart_card.dart';
import '../../widgets/common/loading_shimmer.dart';
import '../../widgets/layout/dashboard_layout.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardProvider>().loadAdmin();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final snap = provider.snapshot;
    return DashboardLayout(
      title: 'Admin Dashboard',
      child: provider.loading
          ? const LoadingShimmer(rows: 8)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: (snap?.metrics.entries ?? <MapEntry<String, num>>[])
                      .map(
                        (e) => SizedBox(
                          width: 250,
                          child: MetricCard(
                            title: e.key,
                            value: _formatMetric(e.key, e.value),
                            icon: Icons.insights,
                            onTap: _routeForMetric(context, e.key),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Add Student',
                        icon: Icons.school_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          '${AppRoutes.students}?add=1',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Add Employee',
                        icon: Icons.badge_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          '${AppRoutes.employees}?add=1',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Add Corporate',
                        icon: Icons.business_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          '${AppRoutes.corporates}?add=1',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Create Sprint',
                        icon: Icons.rocket_launch_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          '${AppRoutes.sprints}?add=1',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Generate Invoice',
                        icon: Icons.receipt_long_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          '${AppRoutes.invoices}?add=1',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Attendance',
                        icon: Icons.fact_check_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.attendance,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Review Leaves',
                        icon: Icons.event_available_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.leavesPending,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Payroll',
                        icon: Icons.account_balance_wallet_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.payroll,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (_, c) {
                    final wide = c.maxWidth > 900;
                    final charts = [
                      LineChartCard(
                        title: 'Applications over time',
                        points:
                            snap?.charts['Applications over time'] ?? const [],
                      ),
                      PieChartCard(
                        title: 'Readiness score distribution',
                        points:
                            snap?.charts['Readiness score distribution'] ??
                            const [],
                      ),
                      BarChartCard(
                        title: 'Revenue from invoices',
                        points:
                            snap?.charts['Revenue from invoices'] ?? const [],
                      ),
                      PieChartCard(
                        title: 'PPO conversion',
                        points: snap?.charts['PPO conversion'] ?? const [],
                      ),
                      BarChartCard(
                        title: 'Leave requests by month',
                        points:
                            snap?.charts['Leave requests by month'] ?? const [],
                      ),
                      BarChartCard(
                        title: 'Attendance by month',
                        points: snap?.charts['Attendance by month'] ?? const [],
                      ),
                    ];
                    return Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: charts
                          .map(
                            (w) => SizedBox(
                              width: wide ? (c.maxWidth - 16) / 2 : c.maxWidth,
                              child: w,
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
    );
  }

  String _formatMetric(String title, num value) {
    if (title.toLowerCase().contains('revenue')) {
      return CurrencyFormatter.inr(value);
    }
    final isWhole = value % 1 == 0;
    final text = value.toStringAsFixed(isWhole ? 0 : 1);
    return title.toLowerCase().contains('attendance %') ||
            title.toLowerCase().contains('percentage')
        ? '$text%'
        : text;
  }

  VoidCallback? _routeForMetric(BuildContext context, String metric) {
    final routes = <String, String>{
      'Total students': AppRoutes.students,
      'Total employees': AppRoutes.employees,
      'Active corporates': AppRoutes.corporates,
      'Ongoing sprints': AppRoutes.sprints,
      'Applications received': AppRoutes.applications,
      'PPOs issued': AppRoutes.ppoOffers,
      'Generated documents': AppRoutes.documents,
      'Pending invoices': AppRoutes.invoices,
      'Pending leave requests': AppRoutes.leavesPending,
      'Pending payroll': AppRoutes.payroll,
      'Attendance records': AppRoutes.attendance,
      'Attendance %': AppRoutes.attendance,
      'Average readiness score': AppRoutes.readiness,
    };
    final route = routes[metric];
    return route == null
        ? null
        : () => Navigator.pushReplacementNamed(context, route);
  }
}

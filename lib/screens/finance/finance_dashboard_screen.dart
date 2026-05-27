import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/cards/action_card.dart';
import '../../widgets/cards/metric_card.dart';
import '../../widgets/charts/bar_chart_card.dart';
import '../../widgets/common/loading_shimmer.dart';
import '../../widgets/layout/dashboard_layout.dart';
import '../shared/role_data_dashboard.dart';

class FinanceDashboardScreen extends StatefulWidget {
  const FinanceDashboardScreen({super.key});

  @override
  State<FinanceDashboardScreen> createState() => _FinanceDashboardScreenState();
}

class _FinanceDashboardScreenState extends State<FinanceDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardProvider>().loadFinance();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DashboardProvider>();
    final s = p.snapshot;
    final linkedId = context.watch<AuthProvider>().appUser?.linkedId ?? '';
    return DashboardLayout(
      title: 'Finance Dashboard',
      child: p.loading
          ? const LoadingShimmer(rows: 8)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children:
                      (s?.metrics.entries ?? <MapEntry<String, num>>[])
                          .map<Widget>(
                            (e) => SizedBox(
                              width: 250,
                              child: MetricCard(
                                title: e.key,
                                value: _formatMetric(e.key, e.value),
                                icon: Icons.payments_outlined,
                              ),
                            ),
                          )
                          .toList()
                        ..addAll(
                          linkedId.isEmpty
                              ? const <Widget>[]
                              : [
                                  FutureBuilder<num>(
                                    future: attendancePercentageFor(linkedId),
                                    builder: (context, snap) => SizedBox(
                                      width: 250,
                                      child: MetricCard(
                                        title: 'Attendance %',
                                        value: snap.hasData
                                            ? _formatMetric(
                                                'Attendance %',
                                                snap.data ?? 0,
                                              )
                                            : '-',
                                        icon: Icons.fact_check_outlined,
                                        onTap: () =>
                                            Navigator.pushReplacementNamed(
                                              context,
                                              AppRoutes.financeAttendance,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                        ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Mark Attendance',
                        icon: Icons.fact_check_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          '${AppRoutes.financeAttendance}?add=1',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Apply Leave',
                        icon: Icons.event_available_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          '${AppRoutes.financeApplyLeave}?add=1',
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
                        title: 'Mark as Paid',
                        icon: Icons.check_circle_outline,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.invoices,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Generate Receipt',
                        icon: Icons.description_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.financeReceipts,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Run Payroll',
                        icon: Icons.account_balance_wallet_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          '${AppRoutes.financePayroll}?add=1',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Salary Structures',
                        icon: Icons.payments_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.financeSalaryStructures,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: ActionCard(
                        title: 'Download PDF',
                        icon: Icons.download_outlined,
                        onTap: () => Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.financeDocuments,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                BarChartCard(
                  title: 'Revenue chart',
                  points: s?.charts['Revenue chart'] ?? const [],
                ),
                const SizedBox(height: 18),
                BarChartCard(
                  title: 'Payroll by month',
                  points: s?.charts['Payroll by month'] ?? const [],
                ),
              ],
            ),
    );
  }

  String _formatMetric(String title, num value) {
    final lower = title.toLowerCase();
    if (lower.contains('revenue') || lower.contains('payroll paid')) {
      return CurrencyFormatter.inr(value);
    }
    final isWhole = value % 1 == 0;
    final text = value.toStringAsFixed(isWhole ? 0 : 1);
    return lower.contains('attendance %') || lower.contains('percentage')
        ? '$text%'
        : text;
  }
}

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/dashboard_service.dart';
import '../common/empty_state.dart';

class PieChartCard extends StatelessWidget {
  const PieChartCard({super.key, required this.title, required this.points});
  final String title;
  final List<ChartPoint> points;
  @override
  Widget build(BuildContext context) {
    final colors = [AppColors.success, AppColors.warning, AppColors.error, AppColors.info, AppColors.accent];
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      SizedBox(height: 240, child: points.isEmpty ? const EmptyState(message: 'No chart data available') : PieChart(PieChartData(sections: [for (var i=0;i<points.length;i++) PieChartSectionData(value: points[i].value, title: points[i].label, color: colors[i%colors.length], radius: 78, titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white))]))),
    ])));
  }
}



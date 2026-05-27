import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../services/dashboard_service.dart';
import '../common/empty_state.dart';

class LineChartCard extends StatelessWidget {
  const LineChartCard({super.key, required this.title, required this.points});
  final String title;
  final List<ChartPoint> points;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
    const SizedBox(height: 12),
    SizedBox(height: 240, child: points.isEmpty ? const EmptyState(message: 'No chart data available') : LineChart(LineChartData(
      gridData: const FlGridData(show: true),
      titlesData: const FlTitlesData(leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)), bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false))),
      borderData: FlBorderData(show: false),
      lineBarsData: [LineChartBarData(isCurved: true, barWidth: 3, spots: [for (var i=0;i<points.length;i++) FlSpot(i.toDouble(), points[i].value)])],
    ))),
  ])));
}



import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/cards/action_card.dart';
import '../../widgets/cards/metric_card.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/layout/dashboard_layout.dart';

class RoleDataDashboard extends StatelessWidget {
  const RoleDataDashboard({
    super.key,
    required this.title,
    required this.active,
    required this.metricLoaders,
    required this.actions,
    this.metricRoutes = const {},
    this.emptyMessage = 'No records found',
  });

  final String title;
  final String active;
  final Map<String, Future<num> Function(String linkedId)> metricLoaders;
  final Map<String, String> metricRoutes;
  final List<ActionCard> actions;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final linkedId = context.watch<AuthProvider>().appUser?.linkedId ?? '';
    return DashboardLayout(
      title: title,
      active: active,
      child: linkedId.isEmpty
          ? EmptyState(message: emptyMessage)
          : FutureBuilder<Map<String, num>>(
              future: _load(linkedId),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: snap.data!.entries.map((e) {
                        final route = metricRoutes[e.key];
                        return SizedBox(
                          width: 250,
                          child: MetricCard(
                            title: e.key,
                            value: _formatMetric(e.key, e.value),
                            icon: Icons.analytics_outlined,
                            onTap: route == null
                                ? null
                                : () => Navigator.pushReplacementNamed(
                                    context,
                                    route,
                                  ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: actions
                          .map((a) => SizedBox(width: 240, child: a))
                          .toList(),
                    ),
                  ],
                );
              },
            ),
    );
  }

  String _formatMetric(String title, num value) {
    final isWhole = value % 1 == 0;
    final text = value.toStringAsFixed(isWhole ? 0 : 1);
    return title.toLowerCase().contains('attendance %') ||
            title.toLowerCase().contains('percentage')
        ? '$text%'
        : text;
  }

  Future<Map<String, num>> _load(String linkedId) async {
    final out = <String, num>{};
    for (final e in metricLoaders.entries) {
      out[e.key] = await e.value(linkedId);
    }
    return out;
  }
}

Future<int> countWhere(String collection, String field, String value) async {
  final snap = await FirebaseFirestore.instance
      .collection(collection)
      .where(field, isEqualTo: value)
      .count()
      .get();
  return snap.count ?? 0;
}

Future<num> readinessFor(String studentId) async {
  final docs = await FirebaseFirestore.instance
      .collection('readiness_scores')
      .where('studentId', isEqualTo: studentId)
      .get();
  if (docs.docs.isEmpty) return 0;
  return docs.docs
          .map((d) => (d.data()['overallScore'] as num?) ?? 0)
          .reduce((a, b) => a + b) /
      docs.docs.length;
}

Future<num> numericFieldForDoc(
  String collection,
  String docId,
  String field,
) async {
  final doc = await FirebaseFirestore.instance
      .collection(collection)
      .doc(docId)
      .get();
  return (doc.data()?[field] as num?) ?? 0;
}

Future<num> studentProfileCompletion(String studentId) async {
  final doc = await FirebaseFirestore.instance
      .collection('students')
      .doc(studentId)
      .get();
  final data = doc.data();
  if (data == null) return 0;
  const fields = [
    'name',
    'email',
    'phone',
    'college',
    'branch',
    'year',
    'skills',
    'resumeUrl',
    'linkedinUrl',
    'githubUrl',
    'portfolioUrl',
  ];
  var filled = 0;
  for (final field in fields) {
    final value = data[field];
    if (value is Iterable && value.isNotEmpty) filled++;
    if (value is String && value.trim().isNotEmpty) filled++;
    if (value != null && value is! Iterable && value is! String) filled++;
  }
  return ((filled / fields.length) * 100).round();
}

Future<num> attendancePercentageFor(
  String linkedId, {
  String field = 'personId',
}) async {
  final docs = await FirebaseFirestore.instance
      .collection('attendance')
      .where(field, isEqualTo: linkedId)
      .get();
  if (docs.docs.isEmpty) return 0;
  final present = docs.docs
      .where(
        (doc) =>
            (doc.data()['status'] ?? '').toString().toLowerCase() == 'present',
      )
      .length;
  return ((present / docs.docs.length) * 100).round();
}

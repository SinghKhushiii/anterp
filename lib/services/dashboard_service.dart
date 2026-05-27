import 'package:cloud_firestore/cloud_firestore.dart';

class ChartPoint {
  final String label;
  final double value;
  const ChartPoint(this.label, this.value);
}

class DashboardSnapshot {
  final Map<String, num> metrics;
  final Map<String, List<ChartPoint>> charts;
  const DashboardSnapshot({required this.metrics, required this.charts});
}

class DashboardService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<int> _count(
    String collection, [
    String? field,
    Object? isEqualTo,
  ]) async {
    Query<Map<String, dynamic>> query = _db.collection(collection);
    if (field != null) query = query.where(field, isEqualTo: isEqualTo);
    final snap = await query.count().get();
    return snap.count ?? 0;
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _docs(
    String collection,
  ) async => (await _db.collection(collection).get()).docs;

  Future<DashboardSnapshot> adminDashboard() async {
    final readinessDocs = await _docs('readiness_scores');
    final invoices = await _docs('invoices');
    final applications = await _docs('applications');
    final leaves = await _docs('leaves');
    final attendance = await _docs('attendance');
    final ppos = await _docs('ppo_offers');
    final payroll = await _docs('payroll_records');
    final avg = readinessDocs.isEmpty
        ? 0
        : readinessDocs
                  .map(
                    (d) => (d.data()['overallScore'] as num?)?.toDouble() ?? 0,
                  )
                  .reduce((a, b) => a + b) /
              readinessDocs.length;
    final presentAttendance = attendance
        .where(
          (d) =>
              (d.data()['status'] ?? '').toString().toLowerCase() == 'present',
        )
        .length;
    final attendancePercentage = attendance.isEmpty
        ? 0
        : (presentAttendance / attendance.length) * 100;
    return DashboardSnapshot(
      metrics: {
        'Total students': await _count('students'),
        'Total employees': await _count('employees'),
        'Active corporates': await _count('corporates', 'status', 'active'),
        'Ongoing sprints': await _count('sprints', 'status', 'Ongoing'),
        'Applications received': applications.length,
        'PPOs issued': ppos.where((d) => d.data()['status'] == 'Issued').length,
        'Generated documents': await _count('documents', 'status', 'Generated'),
        'Pending invoices': await _count(
          'invoices',
          'paymentStatus',
          'Pending',
        ),
        'Pending leave requests': leaves
            .where((d) => d.data()['status'] == 'Pending')
            .length,
        'Attendance records': attendance.length,
        'Attendance %': attendancePercentage,
        'Pending payroll': payroll
            .where((d) => d.data()['paymentStatus'] == 'Pending')
            .length,
        'Average readiness score': avg,
      },
      charts: {
        'Applications over time': _monthly(applications, 'createdAt'),
        'Readiness score distribution': _distribution(readinessDocs),
        'Revenue from invoices': _monthlyAmount(
          invoices,
          'createdAt',
          'totalAmount',
        ),
        'PPO conversion': _statusCounts(ppos, 'status'),
        'Leave requests by month': _monthly(leaves, 'createdAt'),
        'Attendance by month': _monthly(attendance, 'date'),
      },
    );
  }

  Future<DashboardSnapshot> financeDashboard() async {
    final invoices = await _docs('invoices');
    final receipts = await _docs('receipts');
    final revenue = invoices
        .where((d) => d.data()['paymentStatus'] == 'Paid')
        .fold<double>(
          0,
          (total, d) =>
              total + ((d.data()['totalAmount'] as num?)?.toDouble() ?? 0),
        );
    final payroll = await _docs('payroll_records');
    final paidPayroll = payroll
        .where((d) => d.data()['paymentStatus'] == 'Paid')
        .fold<double>(
          0,
          (total, d) =>
              total + ((d.data()['netPayable'] as num?)?.toDouble() ?? 0),
        );
    return DashboardSnapshot(
      metrics: {
        'Total revenue': revenue,
        'Pending payments': invoices
            .where((d) => d.data()['paymentStatus'] == 'Pending')
            .length,
        'Paid invoices': invoices
            .where((d) => d.data()['paymentStatus'] == 'Paid')
            .length,
        'Overdue invoices': invoices
            .where((d) => d.data()['paymentStatus'] == 'Overdue')
            .length,
        'Generated receipts': receipts.length,
        'Payroll pending': payroll
            .where((d) => d.data()['paymentStatus'] == 'Pending')
            .length,
        'Payroll paid': paidPayroll,
      },
      charts: {
        'Revenue chart': _monthlyAmount(invoices, 'createdAt', 'totalAmount'),
        'Payroll by month': _monthlyAmount(payroll, 'createdAt', 'netPayable'),
      },
    );
  }

  List<ChartPoint> _monthly(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String field,
  ) {
    final buckets = <String, double>{};
    for (final d in docs) {
      final value = d.data()[field];
      final date = value is Timestamp ? value.toDate() : null;
      if (date == null) continue;
      final key = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      buckets[key] = (buckets[key] ?? 0) + 1;
    }
    return buckets.entries.map((e) => ChartPoint(e.key, e.value)).toList()
      ..sort((a, b) => a.label.compareTo(b.label));
  }

  List<ChartPoint> _monthlyAmount(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String dateField,
    String amountField,
  ) {
    final buckets = <String, double>{};
    for (final d in docs) {
      final data = d.data();
      final date = data[dateField] is Timestamp
          ? (data[dateField] as Timestamp).toDate()
          : null;
      if (date == null) continue;
      final key = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      buckets[key] =
          (buckets[key] ?? 0) + ((data[amountField] as num?)?.toDouble() ?? 0);
    }
    return buckets.entries.map((e) => ChartPoint(e.key, e.value)).toList()
      ..sort((a, b) => a.label.compareTo(b.label));
  }

  List<ChartPoint> _statusCounts(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String field,
  ) {
    final buckets = <String, double>{};
    for (final d in docs) {
      final key = (d.data()[field] ?? 'Unknown').toString();
      buckets[key] = (buckets[key] ?? 0) + 1;
    }
    return buckets.entries.map((e) => ChartPoint(e.key, e.value)).toList();
  }

  List<ChartPoint> _distribution(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final buckets = {
      'Excellent': 0.0,
      'Job Ready': 0.0,
      'Needs Improvement': 0.0,
      'Not Ready': 0.0,
    };
    for (final d in docs) {
      final score = (d.data()['overallScore'] as num?)?.toDouble() ?? 0;
      final key = score >= 90
          ? 'Excellent'
          : score >= 75
          ? 'Job Ready'
          : score >= 60
          ? 'Needs Improvement'
          : 'Not Ready';
      buckets[key] = buckets[key]! + 1;
    }
    return buckets.entries
        .where((e) => e.value > 0)
        .map((e) => ChartPoint(e.key, e.value))
        .toList();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';

class IdGeneratorService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const Map<String, String> prefixes = {
    'students': 'ANT-STU',
    'employees': 'ANT-EMP',
    'corporates': 'ANT-CORP',
    'mentors': 'ANT-MEN',
    'sprints': 'ANT-SPR',
    'applications': 'ANT-APP',
    'evaluations': 'ANT-EVAL',
    'certificates': 'ANT-CERT',
    'invoices': 'ANT-INV',
    'receipts': 'ANT-REC',
    'ppo_offers': 'ANT-PPO',
    'documents': 'ANT-DOC',
    'leaves': 'ANT-LEV',
    'attendance': 'ANT-ATT',
    'salary_structures': 'ANT-SAL',
    'payroll_records': 'ANT-PAY',
  };

  String _format(String prefix, int year, int value) => '$prefix-$year-${value.toString().padLeft(4, '0')}';

  Future<String> previewNextId(String module) async {
    final year = DateTime.now().year;
    final prefix = prefixes[module] ?? 'ANT-${module.toUpperCase()}';
    final doc = await _db.collection('counters').doc(module).get();
    final data = doc.data();
    final current = data == null || data['year'] != year ? 0 : (data['currentValue'] as num?)?.toInt() ?? 0;
    return _format(prefix, year, current + 1);
  }

  Future<String> generateId(String module) async {
    final year = DateTime.now().year;
    final prefix = prefixes[module] ?? 'ANT-${module.toUpperCase()}';
    final ref = _db.collection('counters').doc(module);
    return _db.runTransaction((transaction) async {
      final snap = await transaction.get(ref);
      final data = snap.data();
      final currentYear = (data?['year'] as num?)?.toInt() ?? year;
      final currentValue = currentYear == year ? ((data?['currentValue'] as num?)?.toInt() ?? 0) : 0;
      final next = currentValue + 1;
      transaction.set(ref, {'currentValue': next, 'prefix': prefix, 'year': year, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      return _format(prefix, year, next);
    });
  }
}





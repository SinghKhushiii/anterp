import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../widgets/common/loading_shimmer.dart';
import '../../widgets/common/toast_helper.dart';
import '../../widgets/layout/dashboard_layout.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _db = FirebaseFirestore.instance;
  final _collections = const ['applications', 'invoices', 'payroll_records', 'salary_structures', 'leaves', 'attendance', 'documents', 'audit_logs', 'students', 'employees', 'corporates'];
  String _collection = 'applications';
  DateTime? _from;
  DateTime? _to;
  bool _loading = false;
  List<Map<String, dynamic>> _rows = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) => DashboardLayout(
        title: 'Reports',
        active: 'Reports',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            const SizedBox(width: 320, child: Text('Reports', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
            OutlinedButton.icon(onPressed: _pickFrom, icon: const Icon(Icons.date_range), label: Text(_from == null ? 'From' : _date(_from!))),
            OutlinedButton.icon(onPressed: _pickTo, icon: const Icon(Icons.event), label: Text(_to == null ? 'To' : _date(_to!))),
            ElevatedButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Refresh')),
            OutlinedButton.icon(onPressed: _rows.isEmpty ? null : _copyCsv, icon: const Icon(Icons.table_view), label: const Text('Copy CSV')),
          ]),
          const SizedBox(height: 16),
          Wrap(spacing: 14, runSpacing: 14, crossAxisAlignment: WrapCrossAlignment.center, children: [
            SizedBox(
              width: 280,
              child: DropdownButtonFormField<String>(
                value: _collection,
                decoration: const InputDecoration(labelText: 'Report Source'),
                items: _collections.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _collection = v);
                  _load();
                },
              ),
            ),
            _summaryCard('Records', _rows.length.toString()),
            if (_collection == 'invoices') _summaryCard('Invoice total', _invoiceTotal().toStringAsFixed(2)),
            if (_collection == 'leaves') _summaryCard('Pending leaves', _rows.where((r) => r['status'] == 'Pending').length.toString()),
          ]),
          const SizedBox(height: 18),
          SizedBox(
            height: 560,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: _loading
                    ? const LoadingShimmer(rows: 8)
                    : _rows.isEmpty
                        ? const Center(child: Text('No report data found'))
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SingleChildScrollView(
                              child: DataTable(
                                columns: _columns().map((c) => DataColumn(label: Text(c))).toList(),
                                rows: _rows.map((row) => DataRow(cells: _columns().map((c) => DataCell(SelectableText(_cell(row[c])))).toList())).toList(),
                              ),
                            ),
                          ),
              ),
            ),
          ),
        ]),
      );

  Widget _summaryCard(String label, String value) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Color(0xFF6B7280))),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          ]),
        ),
      );

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final snap = await _db.collection(_collection).limit(500).get();
      final rows = snap.docs.map((d) => {'_docId': d.id, ...d.data()}).where(_inDateRange).toList();
      rows.sort((a, b) => _sortDate(b).compareTo(_sortDate(a)));
      if (mounted) setState(() => _rows = rows);
    } catch (e) {
      if (mounted) ToastHelper.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _inDateRange(Map<String, dynamic> row) {
    final dt = _sortDate(row);
    if (_from != null && dt.isBefore(DateTime(_from!.year, _from!.month, _from!.day))) return false;
    if (_to != null && dt.isAfter(DateTime(_to!.year, _to!.month, _to!.day, 23, 59, 59))) return false;
    return true;
  }

  DateTime _sortDate(Map<String, dynamic> row) {
    for (final key in ['createdAt', 'updatedAt', 'generatedAt', 'appliedAt', 'applicationDate', 'timestamp']) {
      final value = row[key];
      if (value is Timestamp) return value.toDate();
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  List<String> _columns() {
    final keys = <String>{};
    for (final row in _rows.take(40)) {
      keys.addAll(row.keys.where((k) => !k.startsWith('_')));
    }
    return ['_docId', ...keys.take(10)];
  }

  double _invoiceTotal() => _rows.fold<double>(0, (total, row) => total + ((row['totalAmount'] as num?)?.toDouble() ?? 0));

  Future<void> _copyCsv() async {
    final columns = _columns();
    final csv = [
      columns.join(','),
      ..._rows.map((row) => columns.map((c) => '"${_cell(row[c]).replaceAll('"', '""')}"').join(',')),
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: csv));
    if (mounted) ToastHelper.success(context, 'CSV copied to clipboard');
  }

  Future<void> _pickFrom() async {
    final picked = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2100), initialDate: _from ?? DateTime.now());
    if (picked != null) {
      setState(() => _from = picked);
      _load();
    }
  }

  Future<void> _pickTo() async {
    final picked = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2100), initialDate: _to ?? DateTime.now());
    if (picked != null) {
      setState(() => _to = picked);
      _load();
    }
  }

  String _date(DateTime value) => '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  String _cell(dynamic value) {
    if (value == null) return '';
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is Iterable) return value.join('; ');
    if (value is Map) return value.entries.map((e) => '${e.key}: ${e.value}').join('; ');
    return value.toString();
  }
}




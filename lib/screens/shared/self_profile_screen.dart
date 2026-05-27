import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/loading_shimmer.dart';
import '../../widgets/common/toast_helper.dart';
import '../../widgets/layout/dashboard_layout.dart';

class SelfProfileScreen extends StatefulWidget {
  const SelfProfileScreen({super.key, this.active = 'Profile'});
  final String active;

  @override
  State<SelfProfileScreen> createState() => _SelfProfileScreenState();
}

class _SelfProfileScreenState extends State<SelfProfileScreen> {
  final _db = FirebaseFirestore.instance;
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _profile = {};
  Map<String, dynamic> _userDoc = {};
  Map<String, int> _stats = {};
  String _recordId = '';
  String _collection = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>().appUser;
    if (auth == null) return;
    setState(() { _loading = true; _error = null; });
    try {
      _userDoc = auth.toMap();
      final target = _profileTarget(auth.role);
      _collection = target.collection;
      _recordId = auth.linkedId;
      if (_collection.isNotEmpty && auth.linkedId.isNotEmpty) {
        final snap = await _db.collection(_collection).doc(auth.linkedId).get();
        _profile = snap.data() ?? {};
      }
      if (_profile.isEmpty && auth.linkedId.isNotEmpty && auth.role == 'finance') {
        final snap = await _db.collection('employees').doc(auth.linkedId).get();
        _collection = 'employees';
        _profile = snap.data() ?? {};
      }
      _profile = {..._userDoc, ..._profile};
      _stats = await _loadStats(auth.role, auth.linkedId);
    } catch (e) {
      _error = _friendlyError(e);
    }
    if (mounted) setState(() => _loading = false);
  }

  _ProfileTarget _profileTarget(String role) => switch (role) {
        'student' => const _ProfileTarget('students', 'studentId'),
        'corporate' => const _ProfileTarget('corporates', 'corporateId'),
        'mentor' => const _ProfileTarget('mentors', 'mentorId'),
        'employee' => const _ProfileTarget('employees', 'employeeId'),
        'finance' => const _ProfileTarget('employees', 'employeeId'),
        'admin' => const _ProfileTarget('employees', 'employeeId'),
        _ => const _ProfileTarget('', ''),
      };

  Future<Map<String, int>> _loadStats(String role, String linkedId) async {
    if (linkedId.isEmpty) return {};
    final stats = <String, int>{};
    Future<int> count(String collection, String field, String value) async {
      final snap = await _db.collection(collection).where(field, isEqualTo: value).get();
      return snap.docs.length;
    }
    if (role == 'student') {
      stats['Applications'] = await count('applications', 'studentId', linkedId);
      stats['Certificates'] = await count('documents', 'studentId', linkedId);
      stats['PPO Offers'] = await count('ppo_offers', 'studentId', linkedId);
      stats['Readiness Scores'] = await count('readiness_scores', 'studentId', linkedId);
      stats['Attendance'] = await count('attendance', 'personId', linkedId);
    } else if (role == 'corporate') {
      stats['Sprints'] = await count('sprints', 'corporateId', linkedId);
      stats['Applicants'] = await count('applications', 'corporateId', linkedId);
      stats['Invoices'] = await count('invoices', 'corporateId', linkedId);
      stats['PPO Offers'] = await count('ppo_offers', 'corporateId', linkedId);
      stats['Attendance'] = await count('attendance', 'corporateId', linkedId);
    } else if (role == 'mentor') {
      stats['Assigned Sprints'] = await count('sprints', 'mentorId', linkedId);
      stats['Evaluations'] = await count('evaluations', 'mentorId', linkedId);
      stats['Leave Records'] = await count('leaves', 'employeeId', linkedId);
      stats['Attendance'] = await count('attendance', 'mentorId', linkedId);
    } else {
      stats['Leave Records'] = await count('leaves', 'employeeId', linkedId);
      stats['Notifications'] = await count('notifications', 'linkedId', linkedId);
      stats['Attendance'] = await count('attendance', 'personId', linkedId);
    }
    return stats;
  }

  @override
  Widget build(BuildContext context) => DashboardLayout(
        title: widget.active,
        active: widget.active,
        child: _loading
            ? const LoadingShimmer(rows: 6)
            : _error != null
                ? Card(child: Padding(padding: const EdgeInsets.all(18), child: Text(_error!, style: const TextStyle(color: Colors.red))))
                : _profile.isEmpty
                    ? const Card(child: Padding(padding: EdgeInsets.all(22), child: Text('No profile record found. Ask admin to link your profile ID.')))
                    : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _headerCard(),
                        const SizedBox(height: 18),
                        if (_stats.isNotEmpty) _statsGrid(),
                        if (_stats.isNotEmpty) const SizedBox(height: 18),
                        _detailsGrid(),
                      ]),
      );

  Widget _headerCard() {
    final name = _displayName();
    final role = (_userDoc['role'] ?? '').toString();
    final email = (_profile['email'] ?? _userDoc['email'] ?? '').toString();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(radius: 34, backgroundColor: const Color(0xFFFACC15), child: Text(name.isEmpty ? 'A' : name[0].toUpperCase(), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF111827)))),
          const SizedBox(width: 18),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name.isEmpty ? 'Profile' : name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(email, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 15)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _chip(role.toUpperCase()),
              if (_recordId.isNotEmpty) _chip(_recordId),
              if ((_profile['status'] ?? '').toString().isNotEmpty) _chip((_profile['status']).toString()),
            ]),
          ])),
          ElevatedButton.icon(onPressed: _downloadPdf, icon: const Icon(Icons.download), label: const Text('Download Profile PDF')),
        ]),
      ),
    );
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: const Color(0xFFFFF3C4), borderRadius: BorderRadius.circular(999)),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
      );

  Widget _statsGrid() => LayoutBuilder(builder: (context, constraints) {
        final cols = constraints.maxWidth > 900 ? 4 : constraints.maxWidth > 600 ? 2 : 1;
        return GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.45,
          children: _stats.entries.map((e) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Flexible(child: Text(e.key, style: const TextStyle(color: Color(0xFF6B7280)), maxLines: 2, overflow: TextOverflow.ellipsis)),
                const SizedBox(height: 6),
                Text(e.value.toString(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              ]),
            ),
          )).toList(),
        );
      });

  Widget _detailsGrid() {
    final entries = _visibleFields();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Profile Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: entries.map((entry) => SizedBox(
              width: 320,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE5E7EB))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_label(entry.key), style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  SelectableText(_value(entry.value), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ]),
              ),
            )).toList(),
          ),
        ]),
      ),
    );
  }

  List<MapEntry<String, dynamic>> _visibleFields() {
    final hidden = {'createdAt', 'updatedAt', '_docId', 'uid', 'profilePhotoUrl'};
    return _profile.entries.where((e) => !hidden.contains(e.key) && _value(e.value).trim().isNotEmpty).toList();
  }

  String _displayName() => (_profile['name'] ?? _profile['companyName'] ?? _userDoc['name'] ?? '').toString();

  String _label(String key) => key.replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(1)}').trim().split(' ').map((word) => word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}').join(' ');

  String _value(dynamic value) {
    if (value == null) return '';
    if (value is Timestamp) return value.toDate().toString().split('.').first;
    if (value is Iterable) return value.join(', ');
    if (value is Map) return value.entries.map((e) => '${e.key}: ${e.value}').join(', ');
    return value.toString();
  }

  Future<void> _downloadPdf() async {
    try {
      final bytes = await _buildPdf();
      final name = _displayName().replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_');
      await Printing.sharePdf(bytes: bytes, filename: 'AntERP_Profile_${name.isEmpty ? _recordId : name}.pdf');
    } catch (e) {
      if (mounted) ToastHelper.error(context, _friendlyError(e));
    }
  }

  Future<Uint8List> _buildPdf() async {
    final pdf = pw.Document();
    final title = _displayName().isEmpty ? 'AntERP Profile' : _displayName();
    final role = (_userDoc['role'] ?? '').toString().toUpperCase();
    final email = (_profile['email'] ?? _userDoc['email'] ?? '').toString();
    final generated = DateTime.now().toIso8601String().split('.').first;
    final details = _visibleFields();
    const dark = PdfColor(0.067, 0.094, 0.153);
    const amber = PdfColor(0.980, 0.800, 0.082);
    const softAmber = PdfColor(1.000, 0.953, 0.765);
    const bg = PdfColor(0.973, 0.980, 0.988);
    const muted = PdfColor(0.420, 0.447, 0.502);

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      footer: (_) => pw.Container(
        padding: const pw.EdgeInsets.only(top: 8),
        decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300, width: 0.6))),
        child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text('AntERP - AntBox Talent Operations ERP', style: const pw.TextStyle(fontSize: 8, color: muted)),
          pw.Text('Generated $generated', style: const pw.TextStyle(fontSize: 8, color: muted)),
        ]),
      ),
      build: (_) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(18),
          decoration: pw.BoxDecoration(color: dark, borderRadius: pw.BorderRadius.circular(12)),
          child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Container(
              width: 54,
              height: 54,
              alignment: pw.Alignment.center,
              decoration: pw.BoxDecoration(color: amber, borderRadius: pw.BorderRadius.circular(999)),
              child: pw.Text(title.isEmpty ? 'A' : title[0].toUpperCase(), style: pw.TextStyle(color: dark, fontSize: 28, fontWeight: pw.FontWeight.bold)),
            ),
            pw.SizedBox(width: 16),
            pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text('AntERP Profile', style: pw.TextStyle(color: amber, fontSize: 12, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              pw.Text(title, style: pw.TextStyle(color: PdfColors.white, fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text(email, style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 10)),
            ])),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: pw.BoxDecoration(color: amber, borderRadius: pw.BorderRadius.circular(999)),
              child: pw.Text(role.isEmpty ? 'PROFILE' : role, style: pw.TextStyle(color: dark, fontSize: 9, fontWeight: pw.FontWeight.bold)),
            ),
          ]),
        ),
        pw.SizedBox(height: 14),
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(color: softAmber, borderRadius: pw.BorderRadius.circular(10), border: pw.Border.all(color: amber, width: 0.8)),
          child: pw.Row(children: [
            _pdfInfoItem('Role', role.isEmpty ? 'Profile' : role, dark, muted),
            _pdfDivider(),
            _pdfInfoItem('Linked ID', _recordId.isEmpty ? 'Not linked' : _recordId, dark, muted),
            _pdfDivider(),
            _pdfInfoItem('Status', (_profile['status'] ?? 'active').toString(), dark, muted),
            _pdfDivider(),
            _pdfInfoItem('Verification', 'VERIFY-${_recordId.isEmpty ? role : _recordId}', dark, muted),
          ]),
        ),
        if (_stats.isNotEmpty) pw.SizedBox(height: 18),
        if (_stats.isNotEmpty) _pdfSectionTitle('Operational Summary', dark, amber),
        if (_stats.isNotEmpty) pw.SizedBox(height: 8),
        if (_stats.isNotEmpty)
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
            columnWidths: const {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(1), 2: pw.FlexColumnWidth(2), 3: pw.FlexColumnWidth(1)},
            children: _statRows(dark, muted),
          ),
        pw.SizedBox(height: 18),
        _pdfSectionTitle('Profile Details', dark, amber),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
          columnWidths: const {0: pw.FlexColumnWidth(1.15), 1: pw.FlexColumnWidth(2.2)},
          children: [
            pw.TableRow(
              decoration: pw.BoxDecoration(color: dark),
              children: [
                _pdfHeaderCell('Field'),
                _pdfHeaderCell('Value'),
              ],
            ),
            ...details.map((entry) => pw.TableRow(
                  decoration: pw.BoxDecoration(color: details.indexOf(entry).isEven ? bg : PdfColors.white),
                  children: [
                    _pdfLabelCell(_label(entry.key), muted),
                    _pdfValueCell(_value(entry.value), dark),
                  ],
                )),
          ],
        ),
      ],
    ));
    return pdf.save();
  }

  pw.Widget _pdfInfoItem(String label, String value, PdfColor dark, PdfColor muted) => pw.Expanded(
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text(label.toUpperCase(), style: pw.TextStyle(fontSize: 7, color: muted, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          pw.Text(value, style: pw.TextStyle(fontSize: 9, color: dark, fontWeight: pw.FontWeight.bold)),
        ]),
      );

  pw.Widget _pdfDivider() => pw.Container(width: 1, height: 28, margin: const pw.EdgeInsets.symmetric(horizontal: 8), color: PdfColors.amber300);

  List<pw.TableRow> _statRows(PdfColor dark, PdfColor muted) {
    final entries = _stats.entries.toList();
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: pw.BoxDecoration(color: dark),
        children: [_pdfHeaderCell('Metric'), _pdfHeaderCell('Value'), _pdfHeaderCell('Metric'), _pdfHeaderCell('Value')],
      ),
    ];
    for (var i = 0; i < entries.length; i += 2) {
      final first = entries[i];
      final second = i + 1 < entries.length ? entries[i + 1] : null;
      rows.add(pw.TableRow(
        decoration: pw.BoxDecoration(color: (i ~/ 2).isEven ? const PdfColor(0.973, 0.980, 0.988) : PdfColors.white),
        children: [
          _pdfLabelCell(first.key, muted),
          _pdfValueCell(first.value.toString(), dark),
          _pdfLabelCell(second?.key ?? '', muted),
          _pdfValueCell(second?.value.toString() ?? '', dark),
        ],
      ));
    }
    return rows;
  }

  pw.Widget _pdfHeaderCell(String text) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: pw.Text(text, style: pw.TextStyle(color: PdfColors.white, fontSize: 9, fontWeight: pw.FontWeight.bold)),
      );

  pw.Widget _pdfLabelCell(String text, PdfColor muted) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: pw.Text(text, style: pw.TextStyle(color: muted, fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
      );

  pw.Widget _pdfValueCell(String text, PdfColor dark) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: pw.Text(text, style: pw.TextStyle(color: dark, fontSize: 9.5, fontWeight: pw.FontWeight.bold)),
      );

  pw.Widget _pdfSectionTitle(String text, PdfColor dark, PdfColor amber) => pw.Row(children: [
        pw.Container(width: 5, height: 16, decoration: pw.BoxDecoration(color: amber, borderRadius: pw.BorderRadius.circular(3))),
        pw.SizedBox(width: 8),
        pw.Text(text, style: pw.TextStyle(fontSize: 15, color: dark, fontWeight: pw.FontWeight.bold)),
      ]);
  String _friendlyError(Object e) {
    final text = e.toString();
    if (text.contains('permission-denied')) return 'You can only access your own profile. Check that your linked ID is correct.';
    return text.replaceFirst('Exception: ', '');
  }
}

class _ProfileTarget {
  final String collection;
  final String idField;
  const _ProfileTarget(this.collection, this.idField);
}









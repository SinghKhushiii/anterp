import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'audit_log_service.dart';
import 'id_generator_service.dart';
import 'storage_service.dart';
import '../models/app_user_model.dart';

class PdfService {
  final StorageService _storage = StorageService();
  final IdGeneratorService _ids = IdGeneratorService();
  final AuditLogService _audit = AuditLogService();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> generateDocumentFromRecord({required String type, required String linkedEntityId, required Map<String, dynamic> record, AppUserModel? user}) async {
    if (record.isEmpty) throw Exception('Cannot generate a document without Firestore record data.');
    final documentId = await _ids.generateId('documents');
    final title = _title(type, record);
    final bytes = await _buildPdf(documentId: documentId, title: title, type: type, record: record);
    final url = await _storage.uploadBytes(bytes: bytes, path: 'documents/$type/$documentId.pdf', contentType: 'application/pdf');
    await _db.collection('documents').doc(documentId).set({
      'documentId': documentId,
      'type': type,
      'linkedEntityId': linkedEntityId,
      'studentId': record['studentId'] ?? '',
      'employeeId': record['employeeId'] ?? '',
      'corporateId': record['corporateId'] ?? '',
      'sprintId': record['sprintId'] ?? '',
      'title': title,
      'pdfUrl': url,
      'status': 'Generated',
      'generatedAt': FieldValue.serverTimestamp(),
    });
    await _audit.log(action: 'generate document', module: 'documents', recordId: documentId, performedBy: user);
    return url;
  }

  Future<Uint8List> buildPreviewBytes({required String type, required String linkedEntityId, required Map<String, dynamic> record}) async {
    final documentId = linkedEntityId.isEmpty ? 'PREVIEW' : 'PREVIEW-$linkedEntityId';
    final title = _title(type, record);
    return _buildPdf(documentId: documentId, title: title, type: type, record: record);
  }

  String _title(String type, Map<String, dynamic> record) {
    final name = record['studentName'] ?? record['employeeName'] ?? record['corporateName'] ?? record['name'] ?? record['companyName'] ?? record['title'] ?? record['invoiceId'] ?? '';
    return '$type ${name.toString().trim()}'.trim();
  }

  Future<Uint8List> _buildPdf({required String documentId, required String title, required String type, required Map<String, dynamic> record}) async {
    final pdf = pw.Document();
    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(18),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.amber, width: 2)),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text('AntERP', style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold)),
            pw.Text('AntBox Talent Operations ERP'),
            pw.SizedBox(height: 18),
            pw.Text(title, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.Text('Document ID: $documentId'),
            pw.Text('Generated: ${DateTime.now().toIso8601String()}'),
            pw.Text('Verification ID: VERIFY-$documentId'),
          ]),
        ),
        pw.SizedBox(height: 20),
        pw.Text('Source Firestore Record', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: const ['Field', 'Value'],
          data: record.entries.where((e) => e.value != null && e.value.toString().isNotEmpty).map((e) => [e.key, e.value.toString()]).toList(),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          cellAlignment: pw.Alignment.centerLeft,
        ),
      ],
    ));
    return pdf.save();
  }
}






import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user_model.dart';
import 'audit_log_service.dart';
import 'id_generator_service.dart';
import 'leave_service.dart';
import 'pdf_service.dart';

class WorkflowService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final IdGeneratorService _ids = IdGeneratorService();
  final AuditLogService _audit = AuditLogService();
  final PdfService _pdf = PdfService();
  final LeaveService _leave = LeaveService();

  Future<void> applyToSprint({required Map<String, dynamic> sprint, required AppUserModel user}) async {
    final studentId = user.linkedId;
    if (studentId.isEmpty) throw Exception('Student profile is not linked.');
    if ((sprint['status'] ?? '') != 'Open') throw Exception('Students can apply only to open sprints.');
    final existing = await _db.collection('applications').where('studentId', isEqualTo: studentId).where('sprintId', isEqualTo: sprint['sprintId']).limit(1).get();
    if (existing.docs.isNotEmpty) throw Exception('You have already applied to this sprint.');
    final studentSnap = await _db.collection('students').doc(studentId).get();
    final student = studentSnap.data() ?? <String, dynamic>{};
    final id = await _ids.generateId('applications');
    await _db.collection('applications').doc(id).set({
      'applicationId': id,
      'studentId': studentId,
      'studentName': student['name'] ?? user.name,
      'sprintId': sprint['sprintId'] ?? '',
      'sprintTitle': sprint['title'] ?? '',
      'corporateId': sprint['corporateId'] ?? '',
      'resumeUrl': student['resumeUrl'] ?? '',
      'portfolioUrl': student['portfolioUrl'] ?? '',
      'applicationDate': FieldValue.serverTimestamp(),
      'screeningStatus': 'Applied',
      'shortlistStatus': 'Applied',
      'finalStatus': 'Applied',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _audit.log(action: 'create', module: 'applications', recordId: id, performedBy: user);
    await notifyLinkedId(linkedId: studentId, title: 'Application submitted', body: 'Your application for ${sprint['title'] ?? 'a sprint'} was submitted.', type: 'success');
  }

  Future<void> applyLeaveFromData({required Map<String, dynamic> data, required AppUserModel user}) async {
    final start = data['startDate'];
    final end = data['endDate'];
    if (start is! Timestamp || end is! Timestamp) throw Exception('Enter startDate and endDate as yyyy-mm-dd.');
    await _leave.applyLeave(
      employeeId: (data['employeeId'] ?? user.linkedId).toString(),
      employeeName: (data['employeeName'] ?? user.name).toString(),
      role: (data['role'] ?? user.role).toString(),
      leaveType: (data['leaveType'] ?? 'Casual Leave').toString(),
      startDate: start.toDate(),
      endDate: end.toDate(),
      reason: (data['reason'] ?? '').toString(),
      user: user,
    );
    await notifyLinkedId(linkedId: user.linkedId, title: 'Leave request submitted', body: 'Your leave request is pending review.', type: 'info');
  }

  Future<void> markInvoicePaid({required Map<String, dynamic> invoice, required AppUserModel user}) async {
    final invoiceId = invoice['invoiceId']?.toString() ?? invoice['_docId']?.toString() ?? '';
    if (invoiceId.isEmpty) throw Exception('Invoice ID missing.');
    await _db.collection('invoices').doc(invoiceId).update({'paymentStatus': 'Paid', 'updatedAt': FieldValue.serverTimestamp()});
    final receiptId = await _ids.generateId('receipts');
    await _db.collection('receipts').doc(receiptId).set({
      'receiptId': receiptId,
      'invoiceId': invoiceId,
      'corporateId': invoice['corporateId'] ?? '',
      'corporateName': invoice['corporateName'] ?? '',
      'amountPaid': invoice['totalAmount'] ?? 0,
      'paymentMode': 'Manual',
      'receiptPdfUrl': '',
      'status': 'Generated',
      'paidAt': FieldValue.serverTimestamp(),
      'generatedAt': FieldValue.serverTimestamp(),
    });
    await _audit.log(action: 'mark invoice paid', module: 'invoices', recordId: invoiceId, performedBy: user);
    await _audit.log(action: 'create', module: 'receipts', recordId: receiptId, performedBy: user);
    final corporateId = (invoice['corporateId'] ?? '').toString();
    if (corporateId.isNotEmpty) await notifyLinkedId(linkedId: corporateId, title: 'Invoice paid', body: 'Invoice $invoiceId has been marked as paid.', type: 'success');
  }

  Future<String> generatePdf({required String type, required String linkedEntityId, required Map<String, dynamic> record, AppUserModel? user}) async {
    final url = await _pdf.generateDocumentFromRecord(type: type, linkedEntityId: linkedEntityId, record: record, user: user);
    final linkedId = (record['studentId'] ?? record['employeeId'] ?? record['corporateId'] ?? '').toString();
    if (linkedId.isNotEmpty) await notifyLinkedId(linkedId: linkedId, title: 'Document generated', body: '$type PDF is ready.', type: 'success');
    return url;
  }

  Future<void> approveLeave(String leaveId, AppUserModel approver) async {
    final snap = await _db.collection('leaves').doc(leaveId).get();
    await _leave.approveLeave(leaveId: leaveId, approver: approver);
    final linkedId = (snap.data()?['employeeId'] ?? '').toString();
    if (linkedId.isNotEmpty) await notifyLinkedId(linkedId: linkedId, title: 'Leave approved', body: 'Your leave request $leaveId was approved.', type: 'success');
  }

  Future<void> rejectLeave(String leaveId, String reason, AppUserModel approver) async {
    final snap = await _db.collection('leaves').doc(leaveId).get();
    await _leave.rejectLeave(leaveId: leaveId, rejectionReason: reason, approver: approver);
    final linkedId = (snap.data()?['employeeId'] ?? '').toString();
    if (linkedId.isNotEmpty) await notifyLinkedId(linkedId: linkedId, title: 'Leave rejected', body: reason, type: 'warning');
  }

  Future<void> cancelLeave(String leaveId, AppUserModel user) => _leave.cancelLeave(leaveId: leaveId, user: user);

  Future<void> markNotificationRead(String docId) async {
    if (docId.isEmpty) return;
    await _db.collection('notifications').doc(docId).update({'read': true});
  }

  Future<Uint8List> previewPdf({required String type, required String linkedEntityId, required Map<String, dynamic> record}) {
    return _pdf.buildPreviewBytes(type: type, linkedEntityId: linkedEntityId, record: record);
  }

  Future<void> updateApplicationStatus({required Map<String, dynamic> application, required String status, required AppUserModel user}) async {
    final applicationId = application['applicationId']?.toString() ?? application['_docId']?.toString() ?? '';
    if (applicationId.isEmpty) throw Exception('Application ID missing.');
    final update = <String, dynamic>{
      'screeningStatus': status == 'Under Review' ? 'Under Review' : application['screeningStatus'] ?? status,
      'shortlistStatus': status == 'Shortlisted' || status == 'Rejected' ? status : application['shortlistStatus'] ?? status,
      'finalStatus': status == 'Selected' || status == 'Completed' || status == 'Rejected' ? status : application['finalStatus'] ?? status,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    await _db.collection('applications').doc(applicationId).update(update);
    await _audit.log(action: 'update application status $status', module: 'applications', recordId: applicationId, performedBy: user);
    final studentId = (application['studentId'] ?? '').toString();
    if (studentId.isNotEmpty) {
      await notifyLinkedId(linkedId: studentId, title: 'Application updated', body: 'Your application $applicationId is now $status.', type: status == 'Rejected' ? 'warning' : 'info');
    }
  }

  Future<void> markAllNotificationsRead(AppUserModel user) async {
    final linkedId = user.role == 'admin' ? null : user.linkedId;
    Query<Map<String, dynamic>> query = _db.collection('notifications').where('read', isEqualTo: false);
    if (linkedId != null && linkedId.isNotEmpty) query = query.where('linkedId', isEqualTo: linkedId);
    final snap = await query.limit(300).get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }

  Future<void> notifyLinkedId({required String linkedId, required String title, required String body, required String type}) async {
    if (linkedId.isEmpty) return;
    final doc = _db.collection('notifications').doc();
    await doc.set({
      'notificationId': doc.id,
      'userId': '',
      'linkedId': linkedId,
      'title': title,
      'body': body,
      'type': type,
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}


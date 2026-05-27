import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user_model.dart';

class AuditLogService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> log({required String action, required String module, required String recordId, AppUserModel? performedBy}) {
    return _db.collection('audit_logs').add({
      'action': action,
      'module': module,
      'recordId': recordId,
      'performedByUid': performedBy?.uid ?? '',
      'performedByName': performedBy?.name ?? '',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}



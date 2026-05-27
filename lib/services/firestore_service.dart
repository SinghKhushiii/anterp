import 'package:cloud_firestore/cloud_firestore.dart';
import 'audit_log_service.dart';
import 'id_generator_service.dart';
import '../models/app_user_model.dart';

class FirestoreService {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final AuditLogService audit = AuditLogService();
  final IdGeneratorService ids = IdGeneratorService();

  Stream<QuerySnapshot<Map<String, dynamic>>> streamCollection(String collection, {Query<Map<String, dynamic>> Function(Query<Map<String, dynamic>> query)? queryBuilder}) {
    Query<Map<String, dynamic>> query = db.collection(collection);
    if (queryBuilder != null) query = queryBuilder(query);
    return query.snapshots();
  }

  Future<List<Map<String, dynamic>>> list(String collection, {Query<Map<String, dynamic>> Function(Query<Map<String, dynamic>> query)? queryBuilder}) async {
    Query<Map<String, dynamic>> query = db.collection(collection);
    if (queryBuilder != null) query = queryBuilder(query);
    final snap = await query.get();
    return snap.docs.map((d) => {...d.data(), '_docId': d.id}).toList();
  }

  Future<Map<String, dynamic>?> getById(String collection, String docId) async {
    final doc = await db.collection(collection).doc(docId).get();
    return doc.data() == null ? null : {...doc.data()!, '_docId': doc.id};
  }

  Future<String> createWithReadableId({required String collection, required String idField, required Map<String, dynamic> data, AppUserModel? user}) async {
    final readableId = await ids.generateId(collection);
    await db.collection(collection).doc(readableId).set({
      ...data,
      idField: readableId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await audit.log(action: 'create', module: collection, recordId: readableId, performedBy: user);
    return readableId;
  }

  Future<void> update({required String collection, required String docId, required Map<String, dynamic> data, AppUserModel? user}) async {
    await db.collection(collection).doc(docId).set({...data, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    await audit.log(action: 'update', module: collection, recordId: docId, performedBy: user);
  }

  Future<void> delete({required String collection, required String docId, AppUserModel? user}) async {
    await db.collection(collection).doc(docId).delete();
    await audit.log(action: 'delete', module: collection, recordId: docId, performedBy: user);
  }
}



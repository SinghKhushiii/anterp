import 'package:flutter/material.dart';
import '../models/app_user_model.dart';
import '../services/firestore_service.dart';

class BaseCollectionProvider extends ChangeNotifier {
  BaseCollectionProvider({required this.collection, required this.idField});
  final String collection;
  final String idField;
  final FirestoreService service = FirestoreService();
  bool loading = false;
  String? error;
  List<Map<String, dynamic>> records = [];

  Future<void> load() async {
    loading = true; error = null; notifyListeners();
    try { records = await service.list(collection); } catch (e) { error = e.toString(); }
    loading = false; notifyListeners();
  }

  Future<String> create(Map<String, dynamic> data, {AppUserModel? user}) async {
    final id = await service.createWithReadableId(collection: collection, idField: idField, data: data, user: user);
    await load();
    return id;
  }

  Future<void> update(String docId, Map<String, dynamic> data, {AppUserModel? user}) async {
    await service.update(collection: collection, docId: docId, data: data, user: user);
    await load();
  }

  Future<void> remove(String docId, {AppUserModel? user}) async {
    await service.delete(collection: collection, docId: docId, user: user);
    await load();
  }

  Future<String> previewNextId() => service.ids.previewNextId(collection);
}



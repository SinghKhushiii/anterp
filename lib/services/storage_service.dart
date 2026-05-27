import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadBytes({required Uint8List bytes, required String path, required String contentType}) async {
    final ref = _storage.ref(path);
    final task = await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return task.ref.getDownloadURL();
  }
}



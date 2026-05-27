import 'model_helpers.dart';

class AppUserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String linkedId;
  final String status;
  final DateTime? createdAt;

  const AppUserModel({required this.uid, required this.name, required this.email, required this.role, required this.linkedId, required this.status, this.createdAt});
  factory AppUserModel.fromMap(Map<String, dynamic> map) => AppUserModel(
    uid: map['uid'] ?? '',
    name: map['name'] ?? '',
    email: map['email'] ?? '',
    role: map['role'] ?? '',
    linkedId: map['linkedId'] ?? '',
    status: map['status'] ?? 'inactive',
    createdAt: dt(map['createdAt']),
  );
  Map<String, dynamic> toMap() => {'uid': uid, 'name': name, 'email': email, 'role': role, 'linkedId': linkedId, 'status': status, 'createdAt': createdAt};
}



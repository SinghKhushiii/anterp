import 'package:cloud_functions/cloud_functions.dart';

class AdminUserService {
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  Future<String> createRoleUser({
    required String name,
    required String email,
    required String password,
    required String role,
    required String linkedId,
    String status = 'active',
  }) async {
    final callable = _functions.httpsCallable('createRoleUser');
    final result = await callable.call<Map<String, dynamic>>({
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      'role': role,
      'linkedId': linkedId.trim(),
      'status': status,
    });
    final data = result.data;
    final uid = data['uid']?.toString() ?? '';
    if (uid.isEmpty) {
      throw Exception('Cloud Function did not return the new user UID.');
    }
    return uid;
  }

  Future<void> runMonthlyLeaveCycleNow() async {
    final callable = _functions.httpsCallable('runMonthlyLeaveCycleNow');
    await callable.call<Map<String, dynamic>>({});
  }
}

import 'package:flutter/material.dart';
import '../models/app_user_model.dart';
import '../services/firestore_service.dart';
import '../services/leave_service.dart';

class LeaveProvider extends ChangeNotifier {
  final FirestoreService firestore = FirestoreService();
  final LeaveService leaveService = LeaveService();
  bool loading = false;
  String? error;
  List<Map<String, dynamic>> leaves = [];
  List<Map<String, dynamic>> balances = [];

  Future<void> loadAll() async {
    loading = true; error = null; notifyListeners();
    try {
      leaves = await firestore.list('leaves');
      balances = await firestore.list('leave_balances');
    } catch (e) { error = e.toString(); }
    loading = false; notifyListeners();
  }

  Future<void> loadForEmployee(String employeeId) async {
    loading = true; error = null; notifyListeners();
    try {
      leaves = await firestore.list('leaves', queryBuilder: (q) => q.where('employeeId', isEqualTo: employeeId));
      balances = await firestore.list('leave_balances', queryBuilder: (q) => q.where('employeeId', isEqualTo: employeeId));
    } catch (e) { error = e.toString(); }
    loading = false; notifyListeners();
  }

  Future<void> apply({required String employeeId, required String employeeName, required String role, required String leaveType, required DateTime startDate, required DateTime endDate, required String reason, AppUserModel? user}) async {
    await leaveService.applyLeave(employeeId: employeeId, employeeName: employeeName, role: role, leaveType: leaveType, startDate: startDate, endDate: endDate, reason: reason, user: user);
    await loadForEmployee(employeeId);
  }

  Future<void> approve(String leaveId, AppUserModel approver) async { await leaveService.approveLeave(leaveId: leaveId, approver: approver); await loadAll(); }
  Future<void> reject(String leaveId, String reason, AppUserModel approver) async { await leaveService.rejectLeave(leaveId: leaveId, rejectionReason: reason, approver: approver); await loadAll(); }
}



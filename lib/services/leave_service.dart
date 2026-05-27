import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user_model.dart';
import '../models/leave_balance_model.dart';
import 'audit_log_service.dart';
import 'id_generator_service.dart';

class LeaveService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final IdGeneratorService _ids = IdGeneratorService();
  final AuditLogService _audit = AuditLogService();

  double numberOfDays(DateTime start, DateTime end) => end.difference(DateTime(start.year, start.month, start.day)).inDays + 1;

  Future<LeaveBalanceModel> ensureMonthlyBalance({required String employeeId, required String employeeName}) async {
    final now = DateTime.now();
    final ref = _db.collection('leave_balances').doc(employeeId);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final existing = snap.data();
      if (existing != null && existing['currentMonth'] == now.month && existing['currentYear'] == now.year) {
        return LeaveBalanceModel.fromMap(existing);
      }
      final previous = existing == null ? null : LeaveBalanceModel.fromMap(existing);
      final previousAvailable = previous?.availableLeaves ?? 0;
      final nextCycle = previous == null ? 1 : previous.cycleMonthCount + 1;
      final reset = nextCycle > 3;
      final cycleMonth = reset ? 1 : nextCycle;
      final carried = reset ? 0.0 : previousAvailable.clamp(0, 2).toDouble();
      final available = (carried + 1).clamp(0, 3).toDouble();
      final data = {
        'employeeId': employeeId,
        'employeeName': employeeName,
        'currentMonth': now.month,
        'currentYear': now.year,
        'availableLeaves': available,
        'usedLeaves': reset ? 0 : (previous?.usedLeaves ?? 0),
        'carriedForwardLeaves': carried,
        'cycleMonthCount': cycleMonth,
        'lastCycleResetAt': reset ? FieldValue.serverTimestamp() : previous?.lastCycleResetAt,
        'lastUpdatedAt': FieldValue.serverTimestamp(),
      };
      tx.set(ref, data, SetOptions(merge: true));
      return LeaveBalanceModel.fromMap({...data, 'lastUpdatedAt': DateTime.now()});
    });
  }

  Future<String> applyLeave({required String employeeId, required String employeeName, required String role, required String leaveType, required DateTime startDate, required DateTime endDate, required String reason, AppUserModel? user}) async {
    final balance = await ensureMonthlyBalance(employeeId: employeeId, employeeName: employeeName);
    final days = numberOfDays(startDate, endDate);
    if (days > balance.availableLeaves) throw Exception('You do not have enough leave balance.');
    final id = await _ids.generateId('leaves');
    await _db.collection('leaves').doc(id).set({
      'leaveId': id,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'role': role,
      'month': DateTime.now().month,
      'year': DateTime.now().year,
      'leaveType': leaveType,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'numberOfDays': days,
      'reason': reason,
      'status': 'Pending',
      'appliedAt': FieldValue.serverTimestamp(),
      'approvedBy': '',
      'approvedAt': null,
      'rejectionReason': '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _audit.log(action: 'create', module: 'leaves', recordId: id, performedBy: user);
    return id;
  }

  Future<void> approveLeave({required String leaveId, required AppUserModel approver}) async {
    final leaveRef = _db.collection('leaves').doc(leaveId);
    await _db.runTransaction((tx) async {
      final leaveSnap = await tx.get(leaveRef);
      final data = leaveSnap.data();
      if (data == null || data['status'] != 'Pending') throw Exception('Leave request is not pending.');
      final employeeId = data['employeeId'] as String;
      final balanceRef = _db.collection('leave_balances').doc(employeeId);
      final balanceSnap = await tx.get(balanceRef);
      final balance = LeaveBalanceModel.fromMap(balanceSnap.data() ?? {'employeeId': employeeId});
      final days = (data['numberOfDays'] as num).toDouble();
      if (days > balance.availableLeaves) throw Exception('You do not have enough leave balance.');
      tx.update(balanceRef, {
        'availableLeaves': balance.availableLeaves - days,
        'usedLeaves': balance.usedLeaves + days,
        'lastUpdatedAt': FieldValue.serverTimestamp(),
      });
      tx.update(leaveRef, {
        'status': 'Approved',
        'approvedBy': approver.uid,
        'approvedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    await _audit.log(action: 'approve leave', module: 'leaves', recordId: leaveId, performedBy: approver);
  }

  Future<void> rejectLeave({required String leaveId, required String rejectionReason, required AppUserModel approver}) async {
    await _db.collection('leaves').doc(leaveId).update({'status': 'Rejected', 'rejectionReason': rejectionReason, 'approvedBy': approver.uid, 'approvedAt': FieldValue.serverTimestamp(), 'updatedAt': FieldValue.serverTimestamp()});
    await _audit.log(action: 'reject leave', module: 'leaves', recordId: leaveId, performedBy: approver);
  }

  Future<void> cancelLeave({required String leaveId, AppUserModel? user}) async {
    final doc = await _db.collection('leaves').doc(leaveId).get();
    if (doc.data()?['status'] != 'Pending') throw Exception('Only pending leave requests can be cancelled.');
    await doc.reference.update({'status': 'Cancelled', 'updatedAt': FieldValue.serverTimestamp()});
    await _audit.log(action: 'cancel leave', module: 'leaves', recordId: leaveId, performedBy: user);
  }
}



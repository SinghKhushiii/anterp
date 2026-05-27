import 'package:flutter/material.dart';
import '../services/dashboard_service.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardService _service = DashboardService();
  DashboardSnapshot? snapshot;
  bool loading = false;
  String? error;

  Future<void> loadAdmin() async => _load(_service.adminDashboard);
  Future<void> loadFinance() async => _load(_service.financeDashboard);

  Future<void> _load(Future<DashboardSnapshot> Function() loader) async {
    loading = true; error = null; notifyListeners();
    try { snapshot = await loader(); } catch (e) { error = e.toString(); }
    loading = false; notifyListeners();
  }
}



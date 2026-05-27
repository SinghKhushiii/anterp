import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) {
    final lower = status.toLowerCase();
    final color = lower.contains('paid') || lower.contains('active') || lower.contains('approved') || lower.contains('selected') || lower.contains('open') ? AppColors.success : lower.contains('pending') || lower.contains('review') || lower.contains('draft') ? AppColors.warning : lower.contains('reject') || lower.contains('overdue') || lower.contains('cancel') ? AppColors.error : AppColors.info;
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(999)), child: Text(status.isEmpty ? '-' : status, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)));
  }
}



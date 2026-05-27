import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class ActionCard extends StatelessWidget {
  const ActionCard({super.key, required this.title, required this.icon, this.onTap});
  final String title;
  final IconData icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [Icon(icon, color: AppColors.primaryDark), const SizedBox(width: 10), Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))), const Icon(Icons.chevron_right, size: 18)]))),
  );
}



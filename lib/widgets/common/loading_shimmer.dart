import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class LoadingShimmer extends StatelessWidget {
  const LoadingShimmer({super.key, this.rows = 5});
  final int rows;
  @override
  Widget build(BuildContext context) => Column(children: List.generate(rows, (i) => Container(
    height: 58,
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(color: AppColors.border.withValues(alpha: .6), borderRadius: BorderRadius.circular(8)),
  )));
}



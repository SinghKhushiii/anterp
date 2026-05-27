import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class ToastHelper {
  static void success(BuildContext context, String message) => _show(context, message, AppColors.success);
  static void error(BuildContext context, String message) => _show(context, message, AppColors.error);
  static void info(BuildContext context, String message) => _show(context, message, AppColors.info);
  static void _show(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }
}



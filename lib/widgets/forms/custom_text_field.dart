import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({super.key, required this.controller, required this.label, this.validator, this.maxLines = 1, this.keyboardType});
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final int maxLines;
  final TextInputType? keyboardType;
  @override
  Widget build(BuildContext context) => TextFormField(controller: controller, validator: validator, maxLines: maxLines, keyboardType: keyboardType, decoration: InputDecoration(labelText: label));
}



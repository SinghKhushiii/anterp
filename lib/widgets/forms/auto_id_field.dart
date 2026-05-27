import 'package:flutter/material.dart';

class AutoIdField extends StatelessWidget {
  const AutoIdField({super.key, required this.future});
  final Future<String> future;
  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
    future: future,
    builder: (context, snap) => TextFormField(readOnly: true, decoration: const InputDecoration(labelText: 'Auto generated ID'), controller: TextEditingController(text: snap.data ?? 'Generating...')),
  );
}



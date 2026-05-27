import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class MissingRoleScreen extends StatelessWidget {
  const MissingRoleScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Card(child: Padding(
    padding: const EdgeInsets.all(28),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.admin_panel_settings_outlined, size: 48),
      const SizedBox(height: 16),
      const Text('User role not assigned. Please contact admin.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      TextButton(onPressed: () => context.read<AuthProvider>().logout(), child: const Text('Logout')),
    ]),
  ))));
}



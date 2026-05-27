import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_navigation.dart';
import '../../providers/auth_provider.dart';
import 'app_sidebar.dart';
import 'top_navbar.dart';

class DashboardLayout extends StatelessWidget {
  const DashboardLayout({
    super.key,
    required this.title,
    required this.child,
    this.active = 'Dashboard',
  });

  final String title;
  final String active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().appUser?.role ?? '';
    final sidebar = AppSidebar(
      role: role,
      active: active,
      onModuleSelected: (module) => AppNavigation.goTo(context, role, module),
    );
    return LayoutBuilder(builder: (context, constraints) {
      final desktop = constraints.maxWidth >= 900;
      return Scaffold(
        drawer: desktop ? null : Drawer(child: sidebar),
        body: Row(children: [
          if (desktop) sidebar,
          Expanded(child: Column(children: [
            TopNavbar(title: active == 'Dashboard' ? title : active),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: child,
              ),
            ),
          ])),
        ]),
      );
    });
  }
}

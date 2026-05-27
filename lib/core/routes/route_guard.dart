import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'app_routes.dart';

class RouteGuard extends StatelessWidget {
  const RouteGuard({super.key, required this.allowedRoles, required this.child});
  final List<String> allowedRoles;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final role = auth.appUser?.role;
    if (auth.firebaseUser == null) return const _Redirect(route: AppRoutes.login);
    if (role == null || role.isEmpty) return const _Redirect(route: AppRoutes.missingRole);
    if (!allowedRoles.contains(role)) return _Redirect(route: AppRoutes.dashboardForRole(role));
    return child;
  }
}

class _Redirect extends StatefulWidget {
  const _Redirect({required this.route});
  final String route;
  @override
  State<_Redirect> createState() => _RedirectState();
}

class _RedirectState extends State<_Redirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => Navigator.of(context).pushReplacementNamed(widget.route));
  }
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}



import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool redirected = false;

  @override
  Widget build(BuildContext context) => Consumer<AuthProvider>(builder: (context, auth, _) {
    if (!auth.loading && !redirected) {
      redirected = true;
      final route = auth.firebaseUser == null ? AppRoutes.login : AppRoutes.dashboardForRole(auth.appUser?.role ?? '');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, route);
      });
    }
    return const Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text('AntERP', style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: AppColors.primaryDark)),
      SizedBox(height: 8),
      Text('AntBox Talent Operations ERP', style: TextStyle(color: AppColors.mutedText)),
      SizedBox(height: 24),
      CircularProgressIndicator(),
    ])));
  });
}

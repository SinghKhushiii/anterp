import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/ant_swarm_background.dart';
import '../../widgets/common/toast_helper.dart';
import '../../widgets/forms/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 850;
          return Row(
            children: [
              if (wide) Expanded(child: _brandPanel()),
              Expanded(child: _loginPanel(context, auth)),
            ],
          );
        },
      ),
    );
  }

  Widget _brandPanel() => Container(
        color: AppColors.primaryDark,
        child: Stack(
          children: [
            const Positioned.fill(child: AntSwarmBackground()),
            const Padding(
              padding: EdgeInsets.all(54),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(AppStrings.appName, style: TextStyle(color: AppColors.accent, fontSize: 48, fontWeight: FontWeight.w900)),
                  SizedBox(height: 12),
                  Text(AppStrings.brandLine, style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                  SizedBox(height: 12),
                  Text(AppStrings.loginTagline, style: TextStyle(color: AppColors.sidebarMuted, fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _loginPanel(BuildContext context, AuthProvider auth) => Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: AntSwarmBackground(count: 18, opacity: 0.48, scale: 0.66, escapeFromLeft: true),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Welcome back', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        const Text('Sign in with your Firebase account.', style: TextStyle(color: AppColors.mutedText)),
                        const SizedBox(height: 24),
                        CustomTextField(controller: email, label: 'Email', validator: Validators.email),
                        const SizedBox(height: 14),
                        CustomTextField(controller: password, label: 'Password', validator: (v) => Validators.required(v, 'Password')),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () async {
                              if (email.text.trim().isEmpty) {
                                ToastHelper.error(context, 'Enter email first');
                                return;
                              }
                              await auth.sendPasswordReset(email.text);
                              if (context.mounted) ToastHelper.success(context, 'Password reset email sent');
                            },
                            child: const Text('Forgot password?'),
                          ),
                        ),
                        if (auth.error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(auth.error!, style: const TextStyle(color: AppColors.error)),
                          ),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: auth.loading ? null : () async {
                              if (!formKey.currentState!.validate()) return;
                              await auth.login(email.text, password.text);
                              if (!context.mounted) return;
                              if (auth.error == null) {
                                Navigator.pushReplacementNamed(context, AppRoutes.dashboardForRole(auth.appUser?.role ?? ''));
                              }
                            },
                            child: auth.loading
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Text('Login'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.signup),
                            child: const Text('Create account'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
}


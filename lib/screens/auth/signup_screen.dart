import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/toast_helper.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(body: LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth > 850;
      return Row(children: [
        if (wide)
          Expanded(
            child: Container(
              color: AppColors.primaryDark,
              padding: const EdgeInsets.all(54),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(AppStrings.appName, style: TextStyle(color: AppColors.accent, fontSize: 48, fontWeight: FontWeight.w900)),
                SizedBox(height: 12),
                Text('Create your AntERP account', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                SizedBox(height: 12),
                Text('Use the same email that admin added to your profile.', style: TextStyle(color: AppColors.sidebarMuted, fontSize: 16)),
              ]),
            ),
          ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: formKey,
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Create account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      const Text('Your email must already exist in an admin-created profile.', style: TextStyle(color: AppColors.mutedText)),
                      const SizedBox(height: 24),
                      TextFormField(controller: email, decoration: const InputDecoration(labelText: 'Email'), validator: Validators.email),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: password,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Password'),
                        validator: (v) {
                          final required = Validators.required(v, 'Password');
                          if (required != null) return required;
                          if ((v ?? '').length < 6) return 'Password must be at least 6 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: confirmPassword,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Confirm password'),
                        validator: (v) {
                          final required = Validators.required(v, 'Confirm password');
                          if (required != null) return required;
                          if (v != password.text) return 'Passwords do not match';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      if (auth.error != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(auth.error!, style: const TextStyle(color: AppColors.error))),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: auth.loading ? null : _signup,
                          child: auth.loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Create Account'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Center(child: TextButton(onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login), child: const Text('Already have an account? Login'))),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]);
    }));
  }

  Future<void> _signup() async {
    if (!formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    await auth.signup(email.text, password.text);
    if (!mounted || auth.error != null) return;
    ToastHelper.success(context, "Linked as ${auth.appUser?.role ?? 'user'}: ${auth.appUser?.linkedId ?? ''}");
    Navigator.pushReplacementNamed(context, AppRoutes.dashboardForRole(auth.appUser?.role ?? ''));
  }
}



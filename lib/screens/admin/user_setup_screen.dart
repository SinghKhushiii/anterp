import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/admin_user_service.dart';
import '../../widgets/common/toast_helper.dart';
import '../../widgets/layout/dashboard_layout.dart';

class UserSetupScreen extends StatefulWidget {
  const UserSetupScreen({super.key});

  @override
  State<UserSetupScreen> createState() => _UserSetupScreenState();
}

class _UserSetupScreenState extends State<UserSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = AdminUserService();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _linkedId = TextEditingController();
  String _role = 'student';
  String _status = 'active';
  bool _creating = false;
  bool _runningLeaveCycle = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _linkedId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DashboardLayout(
        title: 'Settings',
        active: 'Settings',
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('User & Operations Setup', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text(
              'Use the no-billing signup flow for students and staff. Cloud Functions are optional and only needed if you later upgrade billing.',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 18),
            _onboardingGuide(),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Create Role User', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 14),
                    Wrap(runSpacing: 14, spacing: 14, children: [
                      _field(_name, 'Name'),
                      _field(_email, 'Email'),
                      _field(_password, 'Temporary Password', obscure: true),
                      _dropdown('Role', _role, ['admin', 'student', 'corporate', 'mentor', 'finance', 'employee'], (v) => setState(() => _role = v!)),
                      _field(_linkedId, 'Linked ID'),
                      _dropdown('Status', _status, ['active', 'inactive'], (v) => setState(() => _status = v!)),
                    ]),
                    const SizedBox(height: 16),
                    Row(children: [
                      ElevatedButton.icon(
                        onPressed: _creating ? null : _createUser,
                        icon: _creating ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.person_add_alt_1),
                        label: const Text('Create Firebase User'),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _runningLeaveCycle ? null : _runLeaveCycle,
                        icon: _runningLeaveCycle ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.calendar_month),
                        label: const Text('Run Leave Cycle Check'),
                      ),
                    ]),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 18),
            _usersTable(),
          ]),
        ),
      );

  Widget _onboardingGuide() => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Text('No-Billing Signup Flow', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            SizedBox(height: 10),
            _GuideStep(number: '1', text: 'Admin adds the student, employee, corporate, or mentor profile with the correct email.'),
            _GuideStep(number: '2', text: 'The person opens Create account and uses that same email with their own password.'),
            _GuideStep(number: '3', text: 'AntERP automatically creates users/{uid}, assigns the role, and links the readable ID.'),
            _GuideStep(number: '4', text: 'Because Firebase Storage billing is not enabled, paste public URLs for resumes and PDFs instead of uploading files.'),
          ]),
        ),
      );

  Widget _usersTable() => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Existing Role Users', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('users').limit(50).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) return const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No users found')));
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('Email')),
                      DataColumn(label: Text('Role')),
                      DataColumn(label: Text('Linked ID')),
                      DataColumn(label: Text('Status')),
                    ],
                    rows: docs.map((doc) {
                      final data = doc.data();
                      return DataRow(cells: [
                        DataCell(Text((data['name'] ?? '').toString())),
                        DataCell(Text((data['email'] ?? '').toString())),
                        DataCell(Text((data['role'] ?? '').toString())),
                        DataCell(Text((data['linkedId'] ?? '').toString())),
                        DataCell(Text((data['status'] ?? '').toString())),
                      ]);
                    }).toList(),
                  ),
                );
              },
            ),
          ]),
        ),
      );

  SizedBox _field(TextEditingController controller, String label, {bool obscure = false}) => SizedBox(
        width: 320,
        child: TextFormField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(labelText: label),
          validator: (v) => (v == null || v.trim().isEmpty) ? '$label is required' : null,
        ),
      );

  SizedBox _dropdown(String label, String value, List<String> values, ValueChanged<String?> onChanged) => SizedBox(
        width: 220,
        child: DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(labelText: label),
          items: values.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: onChanged,
        ),
      );

  Future<void> _createUser() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _creating = true);
    try {
      final uid = await _service.createRoleUser(
        name: _name.text,
        email: _email.text,
        password: _password.text,
        role: _role,
        linkedId: _linkedId.text,
        status: _status,
      );
      if (!mounted) return;
      ToastHelper.success(context, 'User created: $uid');
      _name.clear();
      _email.clear();
      _password.clear();
      _linkedId.clear();
    } catch (e) {
      if (mounted) ToastHelper.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _runLeaveCycle() async {
    setState(() => _runningLeaveCycle = true);
    try {
      await _service.runMonthlyLeaveCycleNow();
      if (mounted) ToastHelper.success(context, 'Leave balances checked');
    } catch (e) {
      if (mounted) ToastHelper.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _runningLeaveCycle = false);
    }
  }
}


class _GuideStep extends StatelessWidget {
  const _GuideStep({required this.number, required this.text});
  final String number;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(radius: 12, child: Text(number, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800))),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: Color(0xFF374151)))),
        ]),
      );
}


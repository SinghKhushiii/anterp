import 'dart:async';
// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/workflow_service.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/loading_shimmer.dart';
import '../../widgets/common/toast_helper.dart';
import '../../widgets/forms/auto_id_field.dart';
import '../../widgets/layout/dashboard_layout.dart';
import '../../widgets/tables/searchable_data_table.dart';

class FieldSpec {
  final String key, label;
  final bool requiredField, numeric, multiline, fileUpload, readOnly;
  final List<String> options;
  final String? lookupCollection, lookupIdField;
  final List<String> lookupLabelFields;
  final Map<String, String> lookupFill;
  const FieldSpec(
    this.key,
    this.label, {
    this.requiredField = false,
    this.numeric = false,
    this.multiline = false,
    this.fileUpload = false,
    this.readOnly = false,
    this.options = const [],
    this.lookupCollection,
    this.lookupIdField,
    this.lookupLabelFields = const [],
    this.lookupFill = const {},
  });
}

typedef RoleQueryBuilder = Query<Map<String, dynamic>> Function(
  Query<Map<String, dynamic>> query,
  AuthProvider auth,
);

class ManagementScreen extends StatefulWidget {
  const ManagementScreen({
    super.key,
    required this.title,
    required this.collection,
    required this.idField,
    required this.columns,
    required this.fields,
    required this.emptyMessage,
    this.active,
    this.queryBuilder,
    this.canAdd = true,
    this.canEdit = true,
    this.canDelete = true,
    this.autoOpenAdd = false,
    this.extraActions = const [],
    this.defaultValues = const {},
  });

  final String title, collection, idField, emptyMessage;
  final String? active;
  final List<String> columns;
  final List<FieldSpec> fields;
  final RoleQueryBuilder? queryBuilder;
  final bool canAdd, canEdit, canDelete, autoOpenAdd;
  final List<TableAction> extraActions;
  final Map<String, dynamic> defaultValues;

  @override
  State<ManagementScreen> createState() => _ManagementScreenState();
}

class _ManagementScreenState extends State<ManagementScreen> {
  final service = FirestoreService();
  final workflows = WorkflowService();
  bool loading = true;
  String? error;
  bool openedInitialAdd = false;
  List<Map<String, dynamic>> records = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await load();
      if (!mounted || openedInitialAdd || !widget.autoOpenAdd || !widget.canAdd) return;
      openedInitialAdd = true;
      await _openForm();
    });
  }

  Future<void> load() async {
    if (mounted) setState(() { loading = true; error = null; });
    try {
      final auth = context.read<AuthProvider>();
      records = await service.list(
        widget.collection,
        queryBuilder: widget.queryBuilder == null ? null : (query) => widget.queryBuilder!(query, auth),
      );
      records = await _withAccountStatus(records);
    } catch (e) {
      error = _friendlyError(e);
      records = [];
    }
    if (mounted) setState(() => loading = false);
  }

  Future<List<Map<String, dynamic>>> _withAccountStatus(List<Map<String, dynamic>> rows) async {
    final appUser = context.read<AuthProvider>().appUser;
    if (appUser?.role != 'admin') return rows;
    final role = switch (widget.collection) {
      'students' => 'student',
      'corporates' => 'corporate',
      'mentors' => 'mentor',
      _ => '',
    };
    if (role.isEmpty && widget.collection != 'employees') return rows;
    final users = await FirebaseFirestore.instance.collection('users').get();
    final linked = <String, Map<String, dynamic>>{};
    for (final doc in users.docs) {
      final data = doc.data();
      final linkedId = (data['linkedId'] ?? '').toString();
      final userRole = (data['role'] ?? '').toString();
      if (linkedId.isEmpty) continue;
      if (widget.collection == 'employees') {
        if (['employee', 'mentor', 'finance', 'admin'].contains(userRole)) linked[linkedId] = data;
      } else if (userRole == role) {
        linked[linkedId] = data;
      }
    }
    return rows.map((row) {
      final id = (row[widget.idField] ?? row['_docId'] ?? '').toString();
      final user = linked[id];
      return {
        ...row,
        'accountStatus': user == null ? 'Not Created' : 'Created',
        'accountEmail': user?['email'] ?? '',
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) => DashboardLayout(
        title: widget.title,
        active: widget.active ?? widget.title,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(widget.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
            if (widget.canAdd)
              ElevatedButton.icon(onPressed: () => _openForm(), icon: const Icon(Icons.add), label: const Text('Add')),
          ]),
          const SizedBox(height: 18),
          if (error != null)
            Card(child: Padding(padding: const EdgeInsets.all(18), child: Text(error!, style: const TextStyle(color: Colors.red))))
          else if (loading)
            const LoadingShimmer(rows: 6)
          else
            SearchableDataTable(
              records: records,
              columns: widget.columns,
              emptyMessage: widget.emptyMessage,
              onView: _showDetails,
              onEdit: widget.canEdit ? _openForm : null,
              onDelete: widget.canDelete ? _delete : null,
              extraActions: widget.extraActions,
              onAction: _handleAction,
            ),
        ]),
      );

  Future<void> _delete(Map<String, dynamic> record) async {
    final id = record[widget.idField]?.toString() ?? record['_docId']?.toString() ?? '';
    if (id.isEmpty) return;
    final ok = await showConfirmDialog(context, title: 'Delete record', message: 'This action cannot be undone.');
    if (!ok || !mounted) return;
    final user = context.read<AuthProvider>().appUser;
    await service.delete(collection: widget.collection, docId: id, user: user);
    if (mounted) ToastHelper.success(context, 'Deleted successfully');
    await load();
  }

  Future<void> _openForm([Map<String, dynamic>? record]) async {
    final result = await showDialog<bool>(context: context, builder: (_) => _RecordForm(screen: widget, record: record));
    if (result == true) await load();
  }

  Future<void> _handleAction(String actionId, Map<String, dynamic> record) async {
    final user = context.read<AuthProvider>().appUser;
    if (user == null) return;
    try {
      if (actionId == 'applySprint') {
        await workflows.applyToSprint(sprint: record, user: user);
        if (mounted) ToastHelper.success(context, 'Application submitted');
      } else if (actionId == 'markPaid') {
        await workflows.markInvoicePaid(invoice: record, user: user);
        if (mounted) ToastHelper.success(context, 'Invoice marked as paid and receipt generated');
      } else if (actionId == 'generatePdf') {
        final id = record[widget.idField]?.toString() ?? record['_docId']?.toString() ?? '';
        final url = await workflows.generatePdf(type: widget.title, linkedEntityId: id, record: record, user: user);
        if (mounted) _showGeneratedLink(url);
      } else if (actionId == 'previewPdf') {
        final id = record[widget.idField]?.toString() ?? record['_docId']?.toString() ?? '';
        final bytes = await workflows.previewPdf(type: widget.title, linkedEntityId: id, record: record);
        if (mounted) _showPdfPreview(bytes);
      } else if (actionId == 'shortlistApplication') {
        await workflows.updateApplicationStatus(application: record, status: 'Shortlisted', user: user);
        if (mounted) ToastHelper.success(context, 'Application shortlisted');
      } else if (actionId == 'rejectApplication') {
        await workflows.updateApplicationStatus(application: record, status: 'Rejected', user: user);
        if (mounted) ToastHelper.success(context, 'Application rejected');
      } else if (actionId == 'selectApplication') {
        await workflows.updateApplicationStatus(application: record, status: 'Selected', user: user);
        if (mounted) ToastHelper.success(context, 'Application selected');
      } else if (actionId == 'completeApplication') {
        await workflows.updateApplicationStatus(application: record, status: 'Completed', user: user);
        if (mounted) ToastHelper.success(context, 'Application completed');
      } else if (actionId == 'markNotificationRead') {
        final id = record['notificationId']?.toString() ?? record['_docId']?.toString() ?? '';
        await workflows.markNotificationRead(id);
        if (mounted) ToastHelper.success(context, 'Notification marked as read');
      } else if (actionId == 'markAllNotificationsRead') {
        await workflows.markAllNotificationsRead(user);
        if (mounted) ToastHelper.success(context, 'Notifications marked as read');
      } else if (actionId == 'approveLeave') {
        final id = record['leaveId']?.toString() ?? record['_docId']?.toString() ?? '';
        await workflows.approveLeave(id, user);
        if (mounted) ToastHelper.success(context, 'Leave approved');
      } else if (actionId == 'rejectLeave') {
        final reason = await _askReason();
        if (reason == null || reason.trim().isEmpty) return;
        final id = record['leaveId']?.toString() ?? record['_docId']?.toString() ?? '';
        await workflows.rejectLeave(id, reason.trim(), user);
        if (mounted) ToastHelper.success(context, 'Leave rejected');
      } else if (actionId == 'cancelLeave') {
        final id = record['leaveId']?.toString() ?? record['_docId']?.toString() ?? '';
        await workflows.cancelLeave(id, user);
        if (mounted) ToastHelper.success(context, 'Leave cancelled');
      }
      await load();
    } catch (e) {
      if (mounted) ToastHelper.error(context, _friendlyError(e));
    }
  }

  Future<String?> _askReason() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rejection reason'),
        content: TextField(controller: controller, maxLines: 3, decoration: const InputDecoration(labelText: 'Reason')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Reject')),
        ],
      ),
    );
  }

  void _showGeneratedLink(String url) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('PDF generated'),
        content: SelectableText(url),
        actions: [
          TextButton(onPressed: () async { await Clipboard.setData(ClipboardData(text: url)); if (mounted) ToastHelper.success(context, 'Link copied'); }, child: const Text('Copy link')),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showPdfPreview(Uint8List bytes) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(28),
        child: SizedBox(
          width: 900,
          height: 720,
          child: PdfPreview(
            build: (_) async => bytes,
            canChangePageFormat: false,
            canChangeOrientation: false,
          ),
        ),
      ),
    );
  }

  void _showDetails(Map<String, dynamic> record) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(widget.title),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: record.entries
                  .where((e) => e.value != null && e.value.toString().isNotEmpty)
                  .map((e) => Padding(padding: const EdgeInsets.only(bottom: 10), child: SelectableText('${e.key}: ${e.value}')))
                  .toList(),
            ),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  String _friendlyError(Object e) {
    final text = e.toString();
    if (text.contains('permission-denied')) return 'Firestore blocked this action for ${widget.collection}. Check that rules are deployed and your role has access.';
    if (text.contains('storage')) return 'Firebase Storage is disabled. Paste a Google Drive or public URL instead of uploading.';
    if (text.contains('failed-precondition') && text.contains('index')) {
      return 'Firestore needs an index for this filtered view. Deploy firestore.indexes.json from the project folder.';
    }
    return text.replaceFirst('Exception: ', '');
  }
}

class _RecordForm extends StatefulWidget {
  const _RecordForm({required this.screen, this.record});
  final ManagementScreen screen;
  final Map<String, dynamic>? record;

  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<_RecordForm> {
  final formKey = GlobalKey<FormState>();
  final service = FirestoreService();
  final workflows = WorkflowService();
  final controllers = <String, TextEditingController>{};
  bool saving = false;
  bool initialDefaultsApplied = false;

  static const double _kiitCampus3Lat = 20.353435;
  static const double _kiitCampus3Lng = 85.824198;
  static const double _kiitCampus3RadiusMeters = 650;

  @override
  void initState() {
    super.initState();
    for (final f in widget.screen.fields) {
      final value = widget.record?[f.key] ?? widget.screen.defaultValues[f.key];
      controllers[f.key] = TextEditingController(text: _initialText(value));
    }
  }


  String _initialText(dynamic value) {
    if (value is Timestamp) return _dateText(value.toDate());
    if (value is DateTime) return _dateText(value);
    if (value is Iterable) return value.join(', ');
    return value?.toString() ?? '';
  }

  bool _isDateField(FieldSpec f) {
    final key = f.key.toLowerCase();
    final label = f.label.toLowerCase();
    return key.contains('date') || key == 'paidat' || key == 'effectivefrom' || label.contains('date');
  }

  String _dateText(DateTime value) => '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  String _timeText(DateTime value) => '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  DateTime? _parseDate(String value) {
    if (value.trim().isEmpty) return null;
    return DateTime.tryParse(value.trim());
  }

  void _syncLeaveDays() {
    if (widget.screen.collection != 'leaves') return;
    final start = _parseDate(controllers['startDate']?.text ?? '');
    final end = _parseDate(controllers['endDate']?.text ?? '');
    if (start == null || end == null) return;
    final days = end.difference(DateTime(start.year, start.month, start.day)).inDays + 1;
    controllers['numberOfDays']?.text = days < 1 ? '0' : days.toString();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialDefaultsApplied) return;
    initialDefaultsApplied = true;
    final user = context.read<AuthProvider>().appUser;
    if (user == null) return;
    if (widget.screen.collection == 'payroll_records') {
      final now = DateTime.now();
      _setIfEmpty('month', now.month.toString());
      _setIfEmpty('year', now.year.toString());
      _setIfEmpty('paymentStatus', 'Pending');
    }
    if (widget.screen.collection == 'salary_structures') {
      _setIfEmpty('status', 'Active');
    }
    if (widget.screen.collection == 'leaves') {
      if (user.role != 'admin') {
        controllers['employeeId']?.text = user.linkedId;
        controllers['employeeName']?.text = user.name;
        controllers['role']?.text = user.role;
      } else {
        _setIfEmpty('employeeId', user.linkedId);
        _setIfEmpty('employeeName', user.name);
        _setIfEmpty('role', user.role);
      }
      _setIfEmpty('status', 'Pending');
      _setIfEmpty('month', DateTime.now().month.toString());
      _setIfEmpty('year', DateTime.now().year.toString());
    }
    if (widget.screen.collection == 'applications' && user.role == 'student') {
      _setIfEmpty('studentId', user.linkedId);
      _setIfEmpty('studentName', user.name);
      _setIfEmpty('screeningStatus', 'Applied');
      _setIfEmpty('shortlistStatus', 'Applied');
      _setIfEmpty('finalStatus', 'Applied');
    }
    if (widget.screen.collection == 'sprints' && user.role == 'corporate') {
      controllers['corporateId']?.text = user.linkedId;
      _setIfEmpty('corporateName', user.name);
    }
    if (widget.screen.collection == 'attendance') {
      final now = DateTime.now();
      _setIfEmpty('date', '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}');
      _setIfEmpty('month', now.month.toString());
      _setIfEmpty('year', now.year.toString());
      _setIfEmpty('status', 'Present');
      _setIfEmpty('markedByUid', user.uid);
      _setIfEmpty('markedByName', user.name);
      if (user.role != 'admin') {
        controllers['personId']?.text = user.linkedId;
        _setIfEmpty('personName', user.name);
        _setIfEmpty('role', user.role);
      }
      if (user.role == 'mentor') _setIfEmpty('mentorId', user.linkedId);
      if (user.role == 'corporate') _setIfEmpty('corporateId', user.linkedId);
    }
  }

  void _setIfEmpty(String key, String value) {
    if ((controllers[key]?.text ?? '').isEmpty) controllers[key]?.text = value;
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.record != null;
    return AlertDialog(
      title: Text(editing ? 'Edit ${widget.screen.title}' : 'Add ${widget.screen.title}'),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (!editing)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AutoIdField(future: service.ids.previewNextId(widget.screen.collection)),
                ),
              ...widget.screen.fields.map((f) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _field(f))),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: saving ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: saving ? null : _save,
          child: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save'),
        ),
      ],
    );
  }

  Widget _field(FieldSpec f) {
    if (f.lookupCollection != null) return _lookupField(f);
    if (f.key == 'location') return _locationField(f);
    if (f.key == 'selfieProofUrl') return _selfieField(f);
    if (_isDateField(f)) return _dateField(f);
    if (f.options.isNotEmpty) {
      return DropdownButtonFormField<String>(
        value: controllers[f.key]!.text.isEmpty ? null : controllers[f.key]!.text,
        decoration: InputDecoration(labelText: f.label),
        items: f.options.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: f.readOnly ? null : (v) => controllers[f.key]!.text = v ?? '',
        validator: f.requiredField ? (v) => Validators.required(v, f.label) : null,
      );
    }
    return Row(children: [
      Expanded(
        child: TextFormField(
          controller: controllers[f.key]!,
          readOnly: f.readOnly,
          maxLines: f.multiline ? 3 : 1,
          keyboardType: f.numeric ? TextInputType.number : null,
          validator: f.requiredField ? (v) => Validators.required(v, f.label) : null,
          decoration: InputDecoration(
            labelText: f.label,
            helperText: f.fileUpload ? 'Paste a public URL. File upload is disabled in no-billing mode.' : null,
          ),
        ),
      ),
      if (f.fileUpload)
        const Tooltip(
          message: 'Firebase Storage is disabled. Paste a Google Drive or public URL instead.',
          child: Padding(
            padding: EdgeInsets.only(left: 8),
            child: Icon(Icons.link, color: Colors.grey),
          ),
        ),
    ]);
  }



  Widget _locationField(FieldSpec f) {
    return Row(children: [
      Expanded(
        child: TextFormField(
          controller: controllers[f.key]!,
          readOnly: true,
          decoration: InputDecoration(
            labelText: f.label,
            helperText: 'Uses browser GPS permission when you click capture.',
          ),
        ),
      ),
      const SizedBox(width: 8),
      OutlinedButton.icon(
        onPressed: () async {
          try {
            final position = await html.window.navigator.geolocation.getCurrentPosition(enableHighAccuracy: true);
            final coords = position.coords;
            final lat = coords?.latitude;
            final lng = coords?.longitude;
            final accuracy = coords?.accuracy;
            if (lat == null || lng == null) return;
            controllers['latitude']?.text = lat.toStringAsFixed(6);
            controllers['longitude']?.text = lng.toStringAsFixed(6);
            controllers['locationAccuracy']?.text = accuracy == null ? '' : accuracy.toStringAsFixed(1);
            controllers['locationCapturedAt']?.text = DateTime.now().toIso8601String();
            controllers['location']?.text = '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
            setState(() {});
          } catch (e) {
            if (mounted) ToastHelper.error(context, 'Location permission was denied or unavailable.');
          }
        },
        icon: const Icon(Icons.my_location),
        label: const Text('Capture'),
      ),
    ]);
  }

  Widget _selfieField(FieldSpec f) {
    return Row(children: [
      Expanded(
        child: TextFormField(
          controller: controllers[f.key]!,
          readOnly: true,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: f.label,
            helperText: 'Stores a small attendance selfie proof, not biometric face recognition.',
          ),
        ),
      ),
      const SizedBox(width: 8),
      OutlinedButton.icon(
        onPressed: () async {
          final input = html.FileUploadInputElement()
            ..accept = 'image/*'
            ..setAttribute('capture', 'user');
          input.click();
          await input.onChange.first;
          final file = input.files?.isEmpty == false ? input.files!.first : null;
          if (file == null) return;
          if (file.size > 700000) {
            if (mounted) ToastHelper.error(context, 'Choose a smaller selfie image under 700 KB.');
            return;
          }
          final reader = html.FileReader();
          final done = Completer<String>();
          reader.onLoad.first.then((_) => done.complete(reader.result as String));
          reader.onError.first.then((_) => done.completeError('Could not read selfie image.'));
          reader.readAsDataUrl(file);
          try {
            controllers[f.key]?.text = await done.future;
            controllers['selfieCapturedAt']?.text = DateTime.now().toIso8601String();
            setState(() {});
          } catch (_) {
            if (mounted) ToastHelper.error(context, 'Could not read selfie image.');
          }
        },
        icon: const Icon(Icons.photo_camera_outlined),
        label: const Text('Capture'),
      ),
    ]);
  }

  Widget _dateField(FieldSpec f) {
    return TextFormField(
      controller: controllers[f.key]!,
      readOnly: true,
      validator: f.requiredField ? (v) => Validators.required(v, f.label) : null,
      decoration: InputDecoration(
        labelText: f.label,
        suffixIcon: const Icon(Icons.calendar_month_outlined),
      ),
      onTap: f.readOnly ? null : () async {
        final current = _parseDate(controllers[f.key]!.text) ?? DateTime.now();
        final picked = await showDatePicker(
          context: context,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
          initialDate: current,
        );
        if (picked == null) return;
        controllers[f.key]!.text = _dateText(picked);
        _syncLeaveDays();
        setState(() {});
      },
    );
  }
  Widget _lookupField(FieldSpec f) {
    return FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance.collection(f.lookupCollection!).get(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return TextFormField(readOnly: true, decoration: InputDecoration(labelText: f.label, suffixIcon: const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))));
        }
        final docs = snap.data?.docs ?? [];
        final values = docs.map((d) {
          final data = d.data();
          final id = (data[f.lookupIdField] ?? d.id).toString();
          return MapEntry(id, data);
        }).toList();
        final current = controllers[f.key]!.text;
        return DropdownButtonFormField<String>(
          value: current.isEmpty || !values.any((e) => e.key == current) ? null : current,
          decoration: InputDecoration(labelText: f.label),
          items: values.map((entry) {
            final label = _lookupLabel(entry.key, entry.value, f.lookupLabelFields);
            return DropdownMenuItem(value: entry.key, child: Text(label, overflow: TextOverflow.ellipsis));
          }).toList(),
          onChanged: f.readOnly ? null : (value) {
            controllers[f.key]!.text = value ?? '';
            final selected = values.where((e) => e.key == value).map((e) => e.value).firstOrNull;
            if (selected != null) {
              for (final fill in f.lookupFill.entries) {
                controllers[fill.key]?.text = (selected[fill.value] ?? '').toString();
              }
            }
            setState(() {});
          },
          validator: f.requiredField ? (v) => Validators.required(v, f.label) : null,
        );
      },
    );
  }

  String _lookupLabel(String id, Map<String, dynamic> data, List<String> fields) {
    final parts = fields.map((f) => (data[f] ?? '').toString()).where((v) => v.isNotEmpty).toList();
    return parts.isEmpty ? id : '${parts.join(' - ')} ($id)';
  }


  double _distanceMeters(double lat1, double lng1, double lat2, double lng2) {
    const earthRadius = 6371000.0;
    final dLat = _radians(lat2 - lat1);
    final dLng = _radians(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_radians(lat1)) * math.cos(_radians(lat2)) * math.sin(dLng / 2) * math.sin(dLng / 2);
    return earthRadius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  double _radians(double degrees) => degrees * math.pi / 180;

  void _validateAttendanceProof(Map<String, dynamic> data, dynamic user) {
    if (widget.screen.collection != 'attendance' || user?.role == 'admin') return;
    final selfie = (data['selfieProofUrl'] ?? '').toString();
    final lat = (data['latitude'] as num?)?.toDouble();
    final lng = (data['longitude'] as num?)?.toDouble();
    if (selfie.isEmpty) throw Exception('Capture your selfie before marking attendance.');
    if (lat == null || lng == null) throw Exception('Capture your location before marking attendance.');
    final distance = _distanceMeters(lat, lng, _kiitCampus3Lat, _kiitCampus3Lng);
    data['distanceFromCampusMeters'] = double.parse(distance.toStringAsFixed(1));
    data['attendanceLocationRule'] = 'KIIT Campus 3 within ${_kiitCampus3RadiusMeters.toStringAsFixed(0)}m';
    if (distance > _kiitCampus3RadiusMeters) {
      throw Exception('You are not near KIIT Campus 3. Attendance can be marked only inside the campus radius.');
    }
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);
    final data = <String, dynamic>{};
    for (final f in widget.screen.fields) {
      final raw = controllers[f.key]!.text.trim();
      if (f.numeric) {
        data[f.key] = num.tryParse(raw) ?? 0;
      } else if (f.key == 'skills' || f.key == 'skillsRequired' || f.key == 'assignedSprintIds') {
        data[f.key] = raw.isEmpty ? <String>[] : raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      } else if (f.key.toLowerCase().contains('date') && raw.isNotEmpty) {
        final parsed = DateTime.tryParse(raw);
        data[f.key] = parsed == null ? raw : Timestamp.fromDate(parsed);
      } else {
        data[f.key] = raw;
      }
    }
    final user = context.read<AuthProvider>().appUser;
    _applyRecordDefaults(data, user);
    try {
      _validateAttendanceProof(data, user);
      if (widget.record == null && widget.screen.collection == 'leaves' && user != null) {
        await workflows.applyLeaveFromData(data: data, user: user);
      } else if (widget.record == null) {
        await service.createWithReadableId(collection: widget.screen.collection, idField: widget.screen.idField, data: data, user: user);
      } else {
        final id = widget.record![widget.screen.idField]?.toString() ?? widget.record!['_docId'].toString();
        await service.update(collection: widget.screen.collection, docId: id, data: data, user: user);
      }
      if (mounted) {
        ToastHelper.success(context, 'Saved successfully');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) ToastHelper.error(context, _friendlyFormError(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  String _friendlyFormError(Object e) {
    final text = e.toString();
    if (text.contains('permission-denied')) return 'Firestore blocked this save. Check your role and Firestore rules.';
    if (text.contains('storage')) return 'Firebase Storage is disabled. Paste a Google Drive or public URL instead of uploading.';
    return text.replaceFirst('Exception: ', '');
  }

  void _applyRecordDefaults(Map<String, dynamic> data, dynamic user) {
    if (widget.screen.collection == 'applications') {
      data.putIfAbsent('applicationDate', () => FieldValue.serverTimestamp());
      data['screeningStatus'] = (data['screeningStatus'] ?? '').toString().isEmpty ? 'Applied' : data['screeningStatus'];
      data['shortlistStatus'] = (data['shortlistStatus'] ?? '').toString().isEmpty ? 'Applied' : data['shortlistStatus'];
      data['finalStatus'] = (data['finalStatus'] ?? '').toString().isEmpty ? 'Applied' : data['finalStatus'];
      if ((data['studentId'] ?? '').toString().isEmpty && user?.role == 'student') {
        data['studentId'] = user.linkedId;
        data['studentName'] = user.name;
      }
    }
    if (widget.screen.collection == 'sprints') {
      data['status'] = (data['status'] ?? '').toString().isEmpty ? 'Draft' : data['status'];
      if (user?.role == 'corporate') {
        data['corporateId'] = user.linkedId;
        if ((data['corporateName'] ?? '').toString().isEmpty) data['corporateName'] = user.name;
      }
    }
    if (widget.screen.collection == 'attendance') {
      final now = DateTime.now();
      final rawDate = data['date'];
      final date = rawDate is Timestamp ? rawDate.toDate() : now;
      data['date'] = Timestamp.fromDate(DateTime(date.year, date.month, date.day));
      data['checkInTime'] = (data['checkInTime'] ?? '').toString().isEmpty ? _timeText(now) : data['checkInTime'];
      data['totalHours'] ??= 0;
      data['month'] = ((data['month'] as num?)?.toInt() ?? 0) == 0 ? date.month : data['month'];
      data['year'] = ((data['year'] as num?)?.toInt() ?? 0) == 0 ? date.year : data['year'];
      data['status'] = (data['status'] ?? '').toString().isEmpty ? 'Present' : data['status'];
      if (user != null) {
        data['markedByUid'] = user.uid;
        data['markedByName'] = user.name;
        if (user.role != 'admin') {
          data['personId'] = user.linkedId;
          data['personName'] = (data['personName'] ?? '').toString().isEmpty ? user.name : data['personName'];
          data['role'] = user.role;
        }
        if (user.role == 'mentor' && (data['mentorId'] ?? '').toString().isEmpty) data['mentorId'] = user.linkedId;
        if (user.role == 'corporate' && (data['corporateId'] ?? '').toString().isEmpty) data['corporateId'] = user.linkedId;
      }
    }
    if (widget.screen.collection == 'salary_structures') {
      data['status'] = (data['status'] ?? '').toString().isEmpty ? 'Active' : data['status'];
    }
    if (widget.screen.collection == 'payroll_records') {
      final now = DateTime.now();
      data['month'] = data['month'] == 0 ? now.month : data['month'];
      data['year'] = data['year'] == 0 ? now.year : data['year'];
      data['paymentStatus'] = (data['paymentStatus'] ?? '').toString().isEmpty ? 'Pending' : data['paymentStatus'];
      final base = (data['baseSalary'] as num?)?.toDouble() ?? 0;
      final allowances = (data['allowances'] as num?)?.toDouble() ?? 0;
      final deductions = (data['deductions'] as num?)?.toDouble() ?? 0;
      final leaveDeductions = (data['leaveDeductions'] as num?)?.toDouble() ?? 0;
      final attendanceDeductions = (data['attendanceDeductions'] as num?)?.toDouble() ?? 0;
      final gross = base + allowances;
      if (((data['grossSalary'] as num?)?.toDouble() ?? 0) == 0) data['grossSalary'] = gross;
      if (((data['netPayable'] as num?)?.toDouble() ?? 0) == 0) {
        data['netPayable'] = (((data['grossSalary'] as num?)?.toDouble() ?? gross) - deductions - leaveDeductions - attendanceDeductions).clamp(0, double.infinity);
      }
    }
    if (widget.screen.collection == 'leaves') {
      final now = DateTime.now();
      data['month'] = data['month'] == 0 ? now.month : data['month'];
      data['year'] = data['year'] == 0 ? now.year : data['year'];
      data['status'] = (data['status'] ?? '').toString().isEmpty ? 'Pending' : data['status'];
      if (user != null && user.role != 'admin') {
        data['employeeId'] = user.linkedId;
        data['employeeName'] = user.name;
        data['role'] = user.role;
      } else if (user != null) {
        if ((data['employeeId'] ?? '').toString().isEmpty) data['employeeId'] = user.linkedId;
        if ((data['employeeName'] ?? '').toString().isEmpty) data['employeeName'] = user.name;
        if ((data['role'] ?? '').toString().isEmpty) data['role'] = user.role;
      }
    }
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
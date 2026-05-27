import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../models/evaluation_model.dart';
import '../../models/readiness_score_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/id_generator_service.dart';
import '../../widgets/cards/action_card.dart';
import '../../widgets/cards/metric_card.dart';
import '../../widgets/common/toast_helper.dart';
import '../../widgets/forms/custom_text_field.dart';
import '../../widgets/layout/dashboard_layout.dart';
import '../shared/role_data_dashboard.dart';

class MentorDashboardScreen extends StatelessWidget {
  const MentorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final linkedId = context.watch<AuthProvider>().appUser?.linkedId ?? '';
    return DashboardLayout(
      title: 'Mentor Dashboard',
      active: 'Dashboard',
      child: FutureBuilder<Map<String, num>>(
        future: _metrics(linkedId),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: snap.data!.entries
                    .map(
                      (e) => SizedBox(
                        width: 250,
                        child: MetricCard(
                          title: e.key,
                          value: _formatMetric(e.key, e.value),
                          icon: Icons.school_outlined,
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 240,
                    child: ActionCard(
                      title: 'Assigned Sprints',
                      icon: Icons.rocket_launch_outlined,
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.mentorSprints,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: ActionCard(
                      title: 'Student Submissions',
                      icon: Icons.assignment_outlined,
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.mentorSubmissions,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: ActionCard(
                      title: 'Create Evaluation',
                      icon: Icons.rate_review_outlined,
                      onTap: () => showDialog(
                        context: context,
                        builder: (_) => const EvaluationDialog(),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: ActionCard(
                      title: 'Mark Attendance',
                      icon: Icons.fact_check_outlined,
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        '${AppRoutes.mentorAttendance}?add=1',
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: ActionCard(
                      title: 'Readiness Reports',
                      icon: Icons.analytics_outlined,
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.mentorReadinessReports,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: ActionCard(
                      title: 'Apply Leave',
                      icon: Icons.event_available_outlined,
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        '${AppRoutes.mentorApplyLeave}?add=1',
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: ActionCard(
                      title: 'Certificates',
                      icon: Icons.workspace_premium_outlined,
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.mentorCertificates,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatMetric(String title, num value) {
    final isWhole = value % 1 == 0;
    final text = value.toStringAsFixed(isWhole ? 0 : 1);
    return title.toLowerCase().contains('attendance %') ? '$text%' : text;
  }

  Future<Map<String, num>> _metrics(String id) async => {
    'Assigned sprints': await countWhere('sprints', 'mentorId', id),
    'Pending evaluations': await countWhere('evaluations', 'mentorId', id),
    'Completed evaluations': await countWhere('evaluations', 'mentorId', id),
    'Attendance records': await countWhere('attendance', 'personId', id),
    'Attendance %': await attendancePercentageFor(id),
    'Average score': await _averageScore(id),
    'My leave history': await countWhere('leaves', 'employeeId', id),
  };

  Future<num> _averageScore(String id) async {
    final docs = await FirebaseFirestore.instance
        .collection('evaluations')
        .where('mentorId', isEqualTo: id)
        .get();
    if (docs.docs.isEmpty) return 0;
    return docs.docs
            .map((d) => (d.data()['overallScore'] as num?) ?? 0)
            .reduce((a, b) => a + b) /
        docs.docs.length;
  }
}

class EvaluationDialog extends StatefulWidget {
  const EvaluationDialog({super.key});

  @override
  State<EvaluationDialog> createState() => _EvaluationDialogState();
}

class _EvaluationDialogState extends State<EvaluationDialog> {
  final studentId = TextEditingController();
  final sprintId = TextEditingController();
  final tech = TextEditingController();
  final problem = TextEditingController();
  final comm = TextEditingController();
  final team = TextEditingController();
  final creative = TextEditingController();
  final feedback = TextEditingController();
  final recommendation = TextEditingController();
  bool saving = false;

  double get overall => EvaluationModel.calculateOverall(
    technicalScore: double.tryParse(tech.text) ?? 0,
    problemSolvingScore: double.tryParse(problem.text) ?? 0,
    communicationScore: double.tryParse(comm.text) ?? 0,
    teamworkScore: double.tryParse(team.text) ?? 0,
    creativityScore: double.tryParse(creative.text) ?? 0,
  );

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Create Evaluation'),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Column(
          children: [
            CustomTextField(controller: studentId, label: 'Student ID'),
            const SizedBox(height: 10),
            CustomTextField(controller: sprintId, label: 'Sprint ID'),
            const SizedBox(height: 10),
            for (final entry in {
              'Technical Score': tech,
              'Problem Solving Score': problem,
              'Communication Score': comm,
              'Teamwork Score': team,
              'Creativity Score': creative,
            }.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CustomTextField(
                  controller: entry.value,
                  label: entry.key,
                  keyboardType: TextInputType.number,
                ),
              ),
            CustomTextField(
              controller: feedback,
              label: 'Feedback',
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            CustomTextField(
              controller: recommendation,
              label: 'Recommendation',
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            AnimatedBuilder(
              animation: Listenable.merge([
                tech,
                problem,
                comm,
                team,
                creative,
              ]),
              builder: (_, __) => Text(
                'Overall readiness score: ${overall.toStringAsFixed(1)}',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: saving ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      ElevatedButton(
        onPressed: saving ? null : _save,
        child: const Text('Save'),
      ),
    ],
  );

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      final auth = context.read<AuthProvider>().appUser;
      final ids = IdGeneratorService();
      final evalId = await ids.generateId('evaluations');
      final scoreId = await ids.generateId('readiness_scores');
      final score = overall;
      final db = FirebaseFirestore.instance;
      await db.collection('evaluations').doc(evalId).set({
        'evaluationId': evalId,
        'studentId': studentId.text.trim(),
        'sprintId': sprintId.text.trim(),
        'mentorId': auth?.linkedId ?? '',
        'technicalScore': double.tryParse(tech.text) ?? 0,
        'problemSolvingScore': double.tryParse(problem.text) ?? 0,
        'communicationScore': double.tryParse(comm.text) ?? 0,
        'teamworkScore': double.tryParse(team.text) ?? 0,
        'creativityScore': double.tryParse(creative.text) ?? 0,
        'feedback': feedback.text.trim(),
        'recommendation': recommendation.text.trim(),
        'overallScore': score,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await db.collection('readiness_scores').doc(scoreId).set({
        'scoreId': scoreId,
        'studentId': studentId.text.trim(),
        'sprintId': sprintId.text.trim(),
        'evaluationId': evalId,
        'technicalScore': double.tryParse(tech.text) ?? 0,
        'problemSolvingScore': double.tryParse(problem.text) ?? 0,
        'communicationScore': double.tryParse(comm.text) ?? 0,
        'teamworkScore': double.tryParse(team.text) ?? 0,
        'creativityScore': double.tryParse(creative.text) ?? 0,
        'overallScore': score,
        'level': ReadinessScoreModel.levelFor(score),
        'recommendation': recommendation.text.trim(),
        'generatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ToastHelper.success(context, 'Evaluation saved');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ToastHelper.error(context, e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}

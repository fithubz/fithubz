import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/core/utils/weekdays.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/ui/screens/plan_editor_screen.dart';
import 'package:fithubz/ui/widgets/exercise_info_sheet.dart';
import 'package:fithubz/ui/widgets/feedback.dart';
import 'package:fithubz/ui/widgets/icon_badge.dart';

/// Shows one plan with all its exercises.
///
/// Used for saved plans ([planId], updates live after editing) and for
/// templates ([PlanDetailScreen.template], with an "Add" button).
class PlanDetailScreen extends StatefulWidget {
  const PlanDetailScreen({super.key, required int this.planId}) : template = null;

  const PlanDetailScreen.template({super.key, required WorkoutPlan this.template})
      : planId = null;

  final int? planId;
  final WorkoutPlan? template;

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  late final Stream<WorkoutPlan?> _plan;

  bool get _isTemplate => widget.template != null;

  @override
  void initState() {
    super.initState();
    final planId = widget.planId;
    _plan = planId == null
        ? Stream.value(widget.template)
        : context
            .read<PlanRepository>()
            .watchAll()
            .map((plans) => plans.where((p) => p.id == planId).firstOrNull);
  }

  void _edit(WorkoutPlan plan) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlanEditorScreen(plan: plan)),
    );
  }

  Future<void> _duplicate(WorkoutPlan plan) async {
    final copy = await context.read<PlanRepository>().duplicate(plan);
    if (mounted) showMessage(context, '"${copy.name}" created');
  }

  Future<void> _delete(WorkoutPlan plan) async {
    final repository = context.read<PlanRepository>();
    final confirmed = await confirmAction(
      context,
      title: 'Delete plan?',
      message: '"${plan.name}" will be deleted permanently.',
    );
    if (!confirmed || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    await repository.delete(plan.id!);
    messenger.showSnackBar(SnackBar(content: Text('"${plan.name}" deleted')));
  }

  Future<void> _addTemplate(WorkoutPlan template) async {
    final repository = context.read<PlanRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await repository.save(template);
    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(content: Text('"${saved.name}" added to your plans')));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<WorkoutPlan?>(
      stream: _plan,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final plan = snapshot.data;
        if (plan == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('This plan does not exist anymore.')),
          );
        }
        return _buildPlan(plan);
      },
    );
  }

  Widget _buildPlan(WorkoutPlan plan) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isTemplate ? 'Template' : 'Plan'),
        actions: _isTemplate
            ? null
            : [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(plan),
                ),
                PopupMenuButton<String>(
                  onSelected: (action) => switch (action) {
                    'duplicate' => _duplicate(plan),
                    _ => _delete(plan),
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isTemplate
            ? () => _addTemplate(plan)
            : () => showMessage(context, 'Workout mode is coming in the next phase'),
        icon: Icon(_isTemplate ? Icons.add : Icons.play_arrow_rounded),
        label: Text(_isTemplate ? 'Add to my plans' : 'Start workout'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          Row(
            children: [
              IconBadge(goalIcon(plan.goal), size: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  plan.name,
                  style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Fact(Icons.flag_outlined, plan.goal.label),
              _Fact(Icons.schedule, '${plan.durationMinutes} min'),
              _Fact(Icons.calendar_today_outlined, formatWeekdays(plan.weekdays)),
            ],
          ),
          if (plan.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              plan.description,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.5),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Trains: ${plan.muscleGroups.map((m) => m.label).join(', ')}',
            style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          Text(
            '${plan.exercises.length} exercises',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < plan.exercises.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  onTap: () => showExerciseInfo(context, plan.exercises[i].exercise),
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.surfaceHigh,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700),
                    ),
                  ),
                  title: Text(plan.exercises[i].exercise.name),
                  subtitle: Text(
                    plan.exercises[i].target.describe() +
                        (plan.exercises[i].restSeconds > 0
                            ? ' · rest ${plan.exercises[i].restSeconds} s'
                            : ''),
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  trailing: const Icon(Icons.info_outline, color: AppColors.textSecondary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.accent),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }
}

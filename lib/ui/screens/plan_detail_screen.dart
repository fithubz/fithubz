import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/core/utils/weekdays.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/ui/screens/plan_editor_screen.dart';
import 'package:fithubz/ui/widgets/exercise_info_sheet.dart';
import 'package:fithubz/ui/widgets/exercise_thumb.dart';
import 'package:fithubz/ui/widgets/feedback.dart';
import 'package:fithubz/ui/widgets/icon_badge.dart';
import 'package:fithubz/ui/widgets/plan_card.dart';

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
    final category = PlanCard.mainCategory(plan);
    final tint = ExerciseThumb.tintOf(category);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            backgroundColor: AppColors.background,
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
            flexibleSpace: FlexibleSpaceBar(
              background: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [tint.withValues(alpha: 0.35), AppColors.background],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                child: Align(
                  alignment: const Alignment(0.7, 0.2),
                  child: Icon(categoryIcon(category), size: 140, color: tint.withValues(alpha: 0.5)),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            sliver: SliverList.list(
              children: [
                Text(
                  (_isTemplate ? 'Template · ${plan.goal.label}' : plan.goal.label).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentBright,
                  ),
                ),
                const SizedBox(height: 6),
                Text(plan.name, style: textTheme.headlineMedium),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 16,
                  runSpacing: 6,
                  children: [
                    _Fact(Icons.schedule, '${plan.durationMinutes} min'),
                    _Fact(Icons.format_list_numbered, '${plan.exercises.length} exercises'),
                    _Fact(Icons.calendar_today_outlined, formatWeekdays(plan.weekdays)),
                  ],
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _isTemplate
                      ? () => _addTemplate(plan)
                      : () => showMessage(context, 'Workout mode is coming in the next phase'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_isTemplate ? Icons.add : Icons.play_arrow_rounded),
                      const SizedBox(width: 8),
                      Text(_isTemplate ? 'Add to my plans' : 'Start workout'),
                    ],
                  ),
                ),
                if (plan.description.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text('About this workout', style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    plan.description,
                    style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.5),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final muscle in plan.muscleGroups)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Text(muscle.label, style: const TextStyle(fontSize: 13)),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text('Workout plan', style: textTheme.titleLarge),
                    const Spacer(),
                    Text(
                      '${plan.exercises.length} exercises',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < plan.exercises.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => showExerciseInfo(context, plan.exercises[i].exercise),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 26,
                                child: Text(
                                  '${i + 1}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.accentBright,
                                  ),
                                ),
                              ),
                              ExerciseThumb(category: plan.exercises[i].exercise.category),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      plan.exercises[i].exercise.name,
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      plan.exercises[i].target.describe(),
                                      style: const TextStyle(color: AppColors.textSecondary),
                                    ),
                                    if (plan.exercises[i].notes.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        plan.exercises[i].notes,
                                        style: const TextStyle(
                                          fontStyle: FontStyle.italic,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }
}

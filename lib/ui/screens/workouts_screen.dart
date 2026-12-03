import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/data/repositories/exercise_repository.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/domain/plan_templates.dart';
import 'package:fithubz/ui/screens/exercise_library_screen.dart';
import 'package:fithubz/ui/screens/plan_detail_screen.dart';
import 'package:fithubz/ui/screens/plan_editor_screen.dart';
import 'package:fithubz/ui/widgets/empty_state.dart';
import 'package:fithubz/ui/widgets/feedback.dart';
import 'package:fithubz/ui/widgets/plan_card.dart';

/// The user's plans and the ready-made templates.
class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  late final Stream<List<WorkoutPlan>> _plans;
  late final Stream<List<Exercise>> _library;

  @override
  void initState() {
    super.initState();
    // Streams are created once, so the database is not queried on every redraw.
    _plans = context.read<PlanRepository>().watchAll();
    _library = context.read<ExerciseRepository>().watchAll();
  }

  void _openEditor() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PlanEditorScreen()),
    );
  }

  void _openPlan(WorkoutPlan plan) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlanDetailScreen(planId: plan.id!)),
    );
  }

  void _openTemplate(WorkoutPlan template) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlanDetailScreen.template(template: template)),
    );
  }

  Future<void> _addTemplate(WorkoutPlan template) async {
    final saved = await context.read<PlanRepository>().save(template);
    if (mounted) showMessage(context, '"${saved.name}" added to your plans');
  }

  Future<bool> _confirmDelete(WorkoutPlan plan) => confirmAction(
        context,
        title: 'Delete plan?',
        message: '"${plan.name}" will be deleted.',
      );

  Future<void> _delete(WorkoutPlan plan) async {
    final repository = context.read<PlanRepository>();
    await repository.delete(plan.id!);
    if (!mounted) return;
    showMessage(
      context,
      '"${plan.name}" deleted',
      action: SnackBarAction(
        label: 'Undo',
        // Save it again as a new plan (the old id is gone).
        onPressed: () => repository.save(plan.toBuilder().setId(null).build()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workouts'),
        actions: [
          IconButton(
            tooltip: 'Exercise library',
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExerciseLibraryScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new-plan',
        onPressed: _openEditor,
        icon: const Icon(Icons.add),
        label: const Text('New plan'),
      ),
      // Outer stream: exercise library (for the templates).
      // Inner stream: the user's plans.
      body: StreamBuilder<List<Exercise>>(
        stream: _library,
        builder: (context, librarySnapshot) => StreamBuilder<List<WorkoutPlan>>(
          stream: _plans,
          builder: (context, planSnapshot) {
            if (planSnapshot.hasError) {
              return Center(child: Text('Could not load plans: ${planSnapshot.error}'));
            }
            if (!planSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final plans = planSnapshot.data!;
            final library = librarySnapshot.data;
            final templates = library == null ? <WorkoutPlan>[] : PlanTemplates(library).all();

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              children: [
                const _SectionTitle('My plans'),
                if (plans.isEmpty)
                  const EmptyState(
                    icon: Icons.fitness_center,
                    title: 'No plans yet',
                    message: 'Tap "New plan" or add one of the templates below.',
                  )
                else
                  for (final plan in plans)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Dismissible(
                        key: ValueKey(plan.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => _confirmDelete(plan),
                        onDismissed: (_) => _delete(plan),
                        background: const _DeleteBackground(),
                        child: PlanCard(plan: plan, onTap: () => _openPlan(plan)),
                      ),
                    ),
                const SizedBox(height: 16),
                const _SectionTitle('Templates', subtitle: 'Add one and make it your own'),
                for (final template in templates)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PlanCard(
                      plan: template,
                      onTap: () => _openTemplate(template),
                      trailing: IconButton.filledTonal(
                        tooltip: 'Add to my plans',
                        icon: const Icon(Icons.add),
                        onPressed: () => _addTemplate(template),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
          if (subtitle != null)
            Text(
              subtitle!,
              style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.delete_outline, color: AppColors.error),
    );
  }
}

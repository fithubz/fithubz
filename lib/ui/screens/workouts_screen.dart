import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/data/repositories/exercise_repository.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/domain/plan_templates.dart';
import 'package:fithubz/ui/screens/exercise_library_screen.dart';
import 'package:fithubz/ui/screens/plan_detail_screen.dart';
import 'package:fithubz/ui/screens/plan_editor_screen.dart';
import 'package:fithubz/ui/widgets/empty_state.dart';
import 'package:fithubz/ui/widgets/feedback.dart';
import 'package:fithubz/ui/widgets/plan_card.dart';

/// The user's plans and the ready-made templates, with search and a
/// filter by goal.
class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  late final Stream<List<WorkoutPlan>> _plans;
  late final Stream<List<Exercise>> _library;
  String _query = '';
  TrainingGoal? _goal;

  @override
  void initState() {
    super.initState();
    // Streams are created once, so the database is not queried on every redraw.
    _plans = context.read<PlanRepository>().watchAll();
    _library = context.read<ExerciseRepository>().watchAll();
  }

  bool _matches(WorkoutPlan plan) {
    if (_goal != null && plan.goal != _goal) return false;
    if (_query.isEmpty) return true;
    return plan.name.toLowerCase().contains(_query) ||
        plan.exercises.any((e) => e.exercise.name.toLowerCase().contains(_query));
  }

  void _push(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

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
            onPressed: () => _push(const ExerciseLibraryScreen()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new-plan',
        onPressed: () => _push(const PlanEditorScreen()),
        icon: const Icon(Icons.add),
        label: const Text('New plan', style: TextStyle(fontWeight: FontWeight.w700)),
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
            final allPlans = planSnapshot.data!;
            final plans = allPlans.where(_matches).toList();
            final library = librarySnapshot.data;
            final templates = library == null
                ? <WorkoutPlan>[]
                : PlanTemplates(library).all().where(_matches).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search plans or exercises',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _GoalChip(
                        label: 'All',
                        selected: _goal == null,
                        onTap: () => setState(() => _goal = null),
                      ),
                      for (final g in TrainingGoal.values)
                        _GoalChip(
                          label: g.label,
                          selected: _goal == g,
                          onTap: () => setState(() => _goal = _goal == g ? null : g),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                _SectionTitle('My plans', trailing: '${plans.length}'),
                if (allPlans.isEmpty)
                  const EmptyState(
                    icon: Icons.fitness_center,
                    title: 'No plans yet',
                    message: 'Tap "New plan" or add one of the templates below.',
                  )
                else if (plans.isEmpty)
                  const EmptyState(
                    icon: Icons.search_off,
                    title: 'No matching plans',
                    message: 'Try another search or goal.',
                  )
                else
                  for (final plan in plans)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Dismissible(
                        key: ValueKey(plan.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => _confirmDelete(plan),
                        onDismissed: (_) => _delete(plan),
                        background: const _DeleteBackground(),
                        child: PlanCard(
                          plan: plan,
                          onTap: () => _push(PlanDetailScreen(planId: plan.id!)),
                        ),
                      ),
                    ),
                const SizedBox(height: 12),
                _SectionTitle('Templates', trailing: '${templates.length}'),
                for (final template in templates)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PlanCard(
                      plan: template,
                      onTap: () => _push(PlanDetailScreen.template(template: template)),
                      action: ArrowButton(
                        icon: Icons.add,
                        onTap: () => _addTemplate(template),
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

class _GoalChip extends StatelessWidget {
  const _GoalChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: selected ? AppColors.onAccent : AppColors.textPrimary,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 12),
      child: Row(
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          if (trailing != null)
            Text(trailing!, style: const TextStyle(color: AppColors.textSecondary)),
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
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Icon(Icons.delete_outline, color: AppColors.error),
    );
  }
}

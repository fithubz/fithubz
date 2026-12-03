import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/core/utils/weekdays.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/domain/validation_exception.dart';
import 'package:fithubz/ui/screens/exercise_library_screen.dart';
import 'package:fithubz/ui/widgets/feedback.dart';
import 'package:fithubz/ui/widgets/icon_badge.dart';
import 'package:fithubz/ui/widgets/target_editor_sheet.dart';

/// Create a new plan or edit an existing one.
///
/// The state of this screen *is* a [WorkoutPlanBuilder]: every change the
/// user makes is a builder call, and "Save" calls `build()`. If the plan
/// is not valid, the builder's error message is shown.
class PlanEditorScreen extends StatefulWidget {
  const PlanEditorScreen({super.key, this.plan});

  /// The plan to edit, or `null` for a new plan.
  final WorkoutPlan? plan;

  @override
  State<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _PlanEditorScreenState extends State<PlanEditorScreen> {
  late final WorkoutPlanBuilder _builder;
  late final TextEditingController _name;
  late final TextEditingController _duration;
  late final TextEditingController _description;
  bool _dirty = false;
  bool _saving = false;

  bool get _isNew => widget.plan == null;

  @override
  void initState() {
    super.initState();
    _builder = widget.plan?.toBuilder() ?? WorkoutPlanBuilder();
    _name = TextEditingController(text: _builder.name);
    _duration = TextEditingController(text: '${_builder.durationMinutes}');
    _description = TextEditingController(text: _builder.description);
  }

  @override
  void dispose() {
    _name.dispose();
    _duration.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Runs a builder call and redraws. Invalid input shows a message.
  void _update(VoidCallback change) {
    try {
      setState(change);
      _dirty = true;
    } on ValidationException catch (e) {
      showMessage(context, e.message, isError: true);
    }
  }

  void _markDirty(String _) {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _addExercise() async {
    final exercise = await Navigator.push<Exercise>(
      context,
      MaterialPageRoute(builder: (_) => const ExerciseLibraryScreen(pickMode: true)),
    );
    if (exercise == null || !mounted) return;
    final result = await showTargetEditor(context, exercise: exercise);
    if (result == null || !mounted) return;
    _update(() => _builder.addExercise(
          exercise,
          result.target,
          restSeconds: result.restSeconds,
        ));
  }

  Future<void> _editExercise(int index) async {
    final entry = _builder.exercises[index];
    final result = await showTargetEditor(context, exercise: entry.exercise, initial: entry);
    if (result == null || !mounted) return;
    _update(() => _builder.replaceExerciseAt(
          index,
          result.target,
          restSeconds: result.restSeconds,
        ));
  }

  void _reorder(int oldIndex, int newIndex) {
    _update(() => _builder.moveExercise(oldIndex, newIndex));
  }

  Future<void> _save() async {
    final repository = context.read<PlanRepository>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final duration = int.tryParse(_duration.text.trim());
      if (duration == null) {
        throw const ValidationException('Please enter the duration in minutes');
      }
      final plan = _builder
          .setName(_name.text)
          .setDescription(_description.text)
          .setDuration(duration)
          .build(); // <- all rules are checked here

      setState(() => _saving = true);
      final saved = await repository.save(plan);
      if (!mounted) return;
      _dirty = false;
      Navigator.pop(context, saved);
      messenger.showSnackBar(
        SnackBar(content: Text(_isNew ? '"${saved.name}" created' : '"${saved.name}" saved')),
      );
    } on ValidationException catch (e) {
      showMessage(context, e.message, isError: true);
    } catch (e) {
      if (mounted) showMessage(context, 'Could not save the plan: $e', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmLeave() async {
    final leave = await confirmAction(
      context,
      title: 'Discard changes?',
      message: 'Your changes to this plan will be lost.',
      confirmLabel: 'Discard',
    );
    if (leave && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final exercises = _builder.exercises;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isNew ? 'New plan' : 'Edit plan'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
        body: ReorderableListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          buildDefaultDragHandles: false,
          header: _buildForm(exercises.length),
          footer: _buildFooter(exercises.isEmpty),
          itemCount: exercises.length,
          onReorderItem: _reorder,
          itemBuilder: (context, index) {
            final entry = exercises[index];
            final rest = entry.restSeconds > 0 ? ' · rest ${entry.restSeconds} s' : '';
            return Padding(
              key: ObjectKey(entry),
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  onTap: () => _editExercise(index),
                  contentPadding: const EdgeInsets.only(left: 4, right: 4),
                  leading: ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.drag_indicator, color: AppColors.textSecondary),
                    ),
                  ),
                  title: Text(entry.exercise.name),
                  subtitle: Text(
                    '${entry.target.describe()}$rest',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _update(() => _builder.removeExerciseAt(index)),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildForm(int exerciseCount) {
    final textTheme = Theme.of(context).textTheme;
    final enough = exerciseCount >= WorkoutPlan.minExercises;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          maxLength: WorkoutPlan.maxNameLength,
          decoration: const InputDecoration(labelText: 'Plan name', hintText: 'e.g. Push Day'),
          onChanged: _markDirty,
        ),
        const SizedBox(height: 4),
        TextField(
          controller: _duration,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Duration', suffixText: 'min'),
          onChanged: _markDirty,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _description,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Description (optional)'),
          onChanged: _markDirty,
        ),
        const SizedBox(height: 20),
        const _Label('Goal'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final goal in TrainingGoal.values)
              ChoiceChip(
                avatar: Icon(goalIcon(goal), size: 18),
                label: Text(goal.label),
                selected: _builder.goal == goal,
                onSelected: (_) => _update(() => _builder.setGoal(goal)),
              ),
          ],
        ),
        const SizedBox(height: 20),
        const _Label('Weekly schedule'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var day = 1; day <= 7; day++)
              FilterChip(
                label: Text(weekdayAbbreviation(day)),
                selected: _builder.weekdays.contains(day),
                onSelected: (selected) => _update(() => selected
                    ? _builder.scheduleOn(day)
                    : _builder.unscheduleFrom(day)),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Text('Exercises', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(
              '$exerciseCount / min ${WorkoutPlan.minExercises}',
              style: TextStyle(color: enough ? AppColors.textSecondary : AppColors.accent),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildFooter(bool empty) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (empty)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Add at least 3 exercises. Tap an exercise to change sets and reps, '
                'drag the handle to change the order.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _addExercise,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

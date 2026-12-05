import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/core/utils/weekdays.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/domain/goal_defaults.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/models/exercise_target.dart';
import 'package:fithubz/domain/models/plan_exercise.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/domain/validation_exception.dart';
import 'package:fithubz/ui/screens/exercise_library_screen.dart';
import 'package:fithubz/ui/widgets/exercise_thumb.dart';
import 'package:fithubz/ui/widgets/feedback.dart';
import 'package:fithubz/ui/widgets/goal_option.dart';
import 'package:fithubz/ui/widgets/icon_badge.dart';
import 'package:fithubz/ui/widgets/value_stepper.dart';

/// Create a new plan or edit an existing one.
///
/// A new plan starts with choosing the goal. Every exercise added afterwards
/// gets sets, reps and rest that fit the goal, and each set can then be
/// changed with +/− buttons.
///
/// The state of this screen *is* a [WorkoutPlanBuilder]: every change is a
/// builder call, and "Save" calls `build()`, which checks all rules.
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
  late final TextEditingController _description;
  late bool _goalChosen;
  int? _expandedIndex;
  bool _dirty = false;
  bool _saving = false;

  bool get _isNew => widget.plan == null;

  @override
  void initState() {
    super.initState();
    _builder = widget.plan?.toBuilder() ?? WorkoutPlanBuilder();
    _name = TextEditingController(text: _builder.name);
    _description = TextEditingController(text: _builder.description);
    _goalChosen = !_isNew;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------- changes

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

  void _chooseGoal(TrainingGoal goal) {
    setState(() {
      _builder
        ..setGoal(goal)
        ..setDuration(GoalDefaults.durationMinutes(goal));
      _goalChosen = true;
      _dirty = true;
    });
  }

  Future<void> _changeGoal() async {
    final goal = await showModalBottomSheet<TrainingGoal>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            children: [
              for (final g in TrainingGoal.values)
                GoalOption(
                  goal: g,
                  selected: g == _builder.goal,
                  onTap: () => Navigator.pop(sheetContext, g),
                ),
            ],
          ),
        ),
      ),
    );
    if (goal != null) _update(() => _builder.setGoal(goal));
  }

  Future<void> _addExercises() async {
    final picked = await Navigator.push<List<Exercise>>(
      context,
      MaterialPageRoute(builder: (_) => const ExerciseLibraryScreen(pickMode: true)),
    );
    if (picked == null || picked.isEmpty || !mounted) return;
    _update(() {
      for (final exercise in picked) {
        _builder.addExerciseWithGoalDefaults(exercise);
      }
      _expandedIndex = _builder.exercises.length - 1;
    });
  }

  void _replace(int index, ExerciseTarget target, {int? restSeconds}) {
    _update(() => _builder.replaceExerciseAt(index, target, restSeconds: restSeconds));
  }

  Future<void> _editNote(int index) async {
    final entry = _builder.exercises[index];
    final controller = TextEditingController(text: entry.notes);
    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Note for ${entry.exercise.name}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 4,
          minLines: 2,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'e.g. "Seat height 4", "Left knee – go lighter"',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (note == null || !mounted) return;
    _update(() => _builder.replaceExerciseAt(index, entry.target, notes: note));
  }

  void _remove(int index) {
    _update(() {
      _builder.removeExerciseAt(index);
      _expandedIndex = null;
    });
  }

  void _reorder(int oldIndex, int newIndex) {
    _update(() {
      _builder.moveExercise(oldIndex, newIndex);
      _expandedIndex = null;
    });
  }

  Future<void> _save() async {
    final repository = context.read<PlanRepository>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final plan = _builder
          .setName(_name.text)
          .setDescription(_description.text)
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

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: _goalChosen ? _buildEditor() : _buildGoalStep(),
    );
  }

  /// Step 1 of a new plan: choose the goal.
  Widget _buildGoalStep() {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('New plan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text("What's your goal?", style: textTheme.headlineMedium),
          const SizedBox(height: 6),
          const Text(
            "We'll fill in sets, reps and rest for every exercise you add. "
            'You can change everything afterwards.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 20),
          for (final goal in TrainingGoal.values)
            GoalOption(goal: goal, selected: false, onTap: () => _chooseGoal(goal)),
        ],
      ),
    );
  }

  /// Step 2: name, schedule and exercises.
  Widget _buildEditor() {
    final exercises = _builder.exercises;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'New plan' : 'Edit plan'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        buildDefaultDragHandles: false,
        header: _buildForm(exercises.length),
        footer: _buildFooter(exercises.isEmpty),
        itemCount: exercises.length,
        onReorderItem: _reorder,
        itemBuilder: (context, index) => Padding(
          key: ObjectKey(exercises[index]),
          padding: const EdgeInsets.only(bottom: 10),
          child: _ExerciseEditorCard(
            index: index,
            entry: exercises[index],
            expanded: _expandedIndex == index,
            onToggle: () => setState(
              () => _expandedIndex = _expandedIndex == index ? null : index,
            ),
            onChanged: (target, {int? restSeconds}) =>
                _replace(index, target, restSeconds: restSeconds),
            onRemove: () => _remove(index),
            onEditNote: () => _editNote(index),
          ),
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
        // Goal (chosen in step 1, can be changed here)
        Card(
          child: ListTile(
            onTap: _changeGoal,
            leading: IconBadge(goalIcon(_builder.goal), size: 20),
            title: Text(_builder.goal.label, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Goal · tap to change',
                style: TextStyle(color: AppColors.textSecondary)),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          maxLength: WorkoutPlan.maxNameLength,
          decoration: const InputDecoration(labelText: 'Plan name', hintText: 'e.g. Push Day'),
          onChanged: _markDirty,
        ),
        const SizedBox(height: 4),
        TextField(
          controller: _description,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Description (optional)'),
          onChanged: _markDirty,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(child: _Label('Duration')),
            ValueStepper(
              value: _builder.durationMinutes.toDouble(),
              step: 5,
              min: 5,
              max: 600,
              unit: 'min',
              label: null,
              onChanged: (v) => _update(() => _builder.setDuration(v!.round())),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const _Label('Weekly schedule'),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var day = 1; day <= 7; day++)
              _DayToggle(
                day: day,
                selected: _builder.weekdays.contains(day),
                onTap: () => _update(() => _builder.weekdays.contains(day)
                    ? _builder.unscheduleFrom(day)
                    : _builder.scheduleOn(day)),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Text('Exercises', style: textTheme.titleLarge),
            const Spacer(),
            Text(
              '$exerciseCount / min ${WorkoutPlan.minExercises}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: enough ? AppColors.textSecondary : AppColors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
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
                'Add at least 3 exercises. They get sets and reps for your goal, '
                'tap one to adjust every set.',
                style: TextStyle(color: AppColors.textSecondary, height: 1.4),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _addExercises,
            icon: const Icon(Icons.add),
            label: const Text('Add exercises'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_isNew ? 'Create plan' : 'Save changes'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// One exercise in the editor
// ---------------------------------------------------------------------------

typedef _TargetChanged = void Function(ExerciseTarget target, {int? restSeconds});

/// Collapsed: name and summary. Expanded: every set with +/− buttons,
/// or minutes/distance for cardio, or rounds for intervals.
class _ExerciseEditorCard extends StatelessWidget {
  const _ExerciseEditorCard({
    required this.index,
    required this.entry,
    required this.expanded,
    required this.onToggle,
    required this.onChanged,
    required this.onRemove,
    required this.onEditNote,
  });

  final int index;
  final PlanExercise entry;
  final bool expanded;
  final VoidCallback onToggle;
  final _TargetChanged onChanged;
  final VoidCallback onRemove;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final exercise = entry.exercise;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: expanded ? AppColors.accent : AppColors.divider),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 8, 10),
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.drag_indicator, color: AppColors.textSecondary),
                    ),
                  ),
                  ExerciseThumb(category: exercise.category, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          entry.restSeconds > 0
                              ? '${entry.target.describe()} · rest ${entry.restSeconds} s'
                              : entry.target.describe(),
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (entry.notes.isNotEmpty && !expanded)
                    const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(Icons.sticky_note_2_outlined,
                          size: 18, color: AppColors.textSecondary),
                    ),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  ..._details(),
                  if (entry.notes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: onEditNote,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceHigh,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.sticky_note_2_outlined,
                                size: 18, color: AppColors.accentBright),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(entry.notes,
                                  style: const TextStyle(fontStyle: FontStyle.italic)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: onEditNote,
                        icon: const Icon(Icons.edit_note, size: 20),
                        label: Text(entry.notes.isEmpty ? 'Add note' : 'Edit note'),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: onRemove,
                        icon: const Icon(Icons.delete_outline, color: AppColors.error),
                        label: const Text('Remove', style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _details() => switch (entry.target) {
        final RepsTarget t => [..._repsRows(t), _restRow()],
        final TimedTarget t => [..._timedRows(t), _restRow()],
        final CardioTarget t => [
            _pairRow(
              ValueStepper(
                label: 'Duration',
                value: t.minutes.toDouble(),
                step: 5,
                min: 1,
                max: 600,
                unit: 'min',
                onChanged: (v) => onChanged(t.withMinutes(v!.round())),
              ),
              ValueStepper(
                label: 'Distance',
                value: t.distanceKm,
                step: 0.5,
                min: 0,
                max: 500,
                unit: 'km',
                decimal: true,
                format: (v) => v == null || v == 0 ? '–' : formatNumber(v),
                onChanged: (v) => onChanged(t.withDistance(v == null || v == 0 ? null : v)),
              ),
            ),
          ],
        final IntervalTarget t => [
            Center(
              child: ValueStepper(
                label: 'Rounds',
                value: t.rounds.toDouble(),
                step: 1,
                min: 1,
                max: 100,
                onChanged: (v) => onChanged(t.copyWith(rounds: v!.round())),
              ),
            ),
            const SizedBox(height: 12),
            _pairRow(
              ValueStepper(
                label: 'Work',
                value: t.workSeconds.toDouble(),
                step: 5,
                min: 5,
                max: 3600,
                unit: 's',
                onChanged: (v) => onChanged(t.copyWith(workSeconds: v!.round())),
              ),
              ValueStepper(
                label: 'Rest',
                value: t.restSeconds.toDouble(),
                step: 5,
                min: 0,
                max: 3600,
                unit: 's',
                onChanged: (v) => onChanged(t.copyWith(restSeconds: v!.round())),
              ),
            ),
          ],
      };

  List<Widget> _repsRows(RepsTarget t) => [
        const _SetHeader(first: 'REPS', second: 'KG'),
        for (var i = 0; i < t.sets.length; i++)
          _SetRow(
            number: i + 1,
            canRemove: t.sets.length > 1,
            onRemove: () => onChanged(t.removeSet(i)),
            first: ValueStepper(
              value: t.sets[i].reps.toDouble(),
              step: 1,
              min: 1,
              max: 200,
              onChanged: (v) => onChanged(t.updateSet(i, t.sets[i].withReps(v!.round()))),
            ),
            second: ValueStepper(
              value: t.sets[i].weightKg,
              step: 2.5,
              min: -200,
              max: 1000,
              decimal: true,
              label: null,
              format: (v) => v == null || v == 0 ? 'BW' : formatNumber(v),
              onChanged: (v) => onChanged(
                t.updateSet(i, t.sets[i].withWeight(v == 0 ? null : v)),
              ),
            ),
          ),
        _AddSetButton(onTap: () => onChanged(t.addSet())),
      ];

  List<Widget> _timedRows(TimedTarget t) => [
        const _SetHeader(first: 'HOLD'),
        for (var i = 0; i < t.secondsPerSet.length; i++)
          _SetRow(
            number: i + 1,
            canRemove: t.secondsPerSet.length > 1,
            onRemove: () => onChanged(t.removeSet(i)),
            first: ValueStepper(
              value: t.secondsPerSet[i].toDouble(),
              step: 5,
              min: 5,
              max: 3600,
              unit: 's',
              onChanged: (v) => onChanged(t.updateSet(i, v!.round())),
            ),
          ),
        _AddSetButton(onTap: () => onChanged(t.addSet())),
      ];

  Widget _restRow() => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            const Expanded(
              child: Text('Rest between sets',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
            ValueStepper(
              value: entry.restSeconds.toDouble(),
              step: 15,
              min: 0,
              max: 900,
              unit: 's',
              onChanged: (v) => onChanged(entry.target, restSeconds: v!.round()),
            ),
          ],
        ),
      );

  Widget _pairRow(Widget a, Widget b) => Row(
        children: [
          Expanded(child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: a))),
          const SizedBox(width: 8),
          Expanded(child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: b))),
        ],
      );
}

class _SetHeader extends StatelessWidget {
  const _SetHeader({required this.first, this.second});

  final String first;
  final String? second;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 11,
      letterSpacing: 1,
      fontWeight: FontWeight.w700,
      color: AppColors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const SizedBox(width: 32, child: Text('SET', style: style)),
          Expanded(child: Center(child: Text(first, style: style))),
          if (second != null) Expanded(child: Center(child: Text(second!, style: style))),
          const SizedBox(width: 32),
        ],
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.number,
    required this.first,
    this.second,
    required this.canRemove,
    required this.onRemove,
  });

  final int number;
  final Widget first;
  final Widget? second;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: CircleAvatar(
              radius: 13,
              backgroundColor: AppColors.surfaceHighest,
              child: Text(
                '$number',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
            ),
          ),
          Expanded(child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: first))),
          if (second != null)
            Expanded(child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: second))),
          SizedBox(
            width: 32,
            child: canRemove
                ? IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: 'Remove set',
                    icon: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
                    onPressed: onRemove,
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class _AddSetButton extends StatelessWidget {
  const _AddSetButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Add set'),
      ),
    );
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({required this.day, required this.selected, required this.onTap});

  final int day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 24,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? AppColors.accent : AppColors.surface,
          border: Border.all(color: selected ? AppColors.accent : AppColors.surfaceHighest),
        ),
        child: Text(
          weekdayLetter(day),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.onAccent : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.textSecondary),
    );
  }
}

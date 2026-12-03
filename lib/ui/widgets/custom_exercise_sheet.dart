import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/data/repositories/exercise_repository.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/validation_exception.dart';

/// Opens a form to create a custom exercise. Returns the saved exercise,
/// or `null` if the user cancelled.
Future<Exercise?> showCustomExerciseSheet(BuildContext context) {
  return showModalBottomSheet<Exercise>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _CustomExerciseSheet(),
  );
}

class _CustomExerciseSheet extends StatefulWidget {
  const _CustomExerciseSheet();

  @override
  State<_CustomExerciseSheet> createState() => _CustomExerciseSheetState();
}

class _CustomExerciseSheetState extends State<_CustomExerciseSheet> {
  final _name = TextEditingController();
  final _instructions = TextEditingController();
  ExerciseCategory _category = ExerciseCategory.strength;
  TrackingType _tracking = ExerciseCategory.strength.defaultTracking;
  MuscleGroup _muscle = MuscleGroup.fullBody;
  Equipment _equipment = Equipment.none;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _instructions.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await context.read<ExerciseRepository>().addCustom(
            Exercise(
              name: _name.text,
              category: _category,
              trackingType: _tracking,
              primaryMuscle: _muscle,
              equipment: _equipment,
              instructions: _instructions.text,
              isCustom: true,
            ),
          );
      if (mounted) Navigator.pop(context, saved);
    } on ValidationException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'New exercise',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ExerciseCategory>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: [
              for (final c in ExerciseCategory.values)
                DropdownMenuItem(value: c, child: Text(c.label)),
            ],
            onChanged: (value) => setState(() {
              _category = value!;
              _tracking = value.defaultTracking;
            }),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<TrackingType>(
            // A new key resets the field when the category changes the default.
            key: ValueKey(_category),
            initialValue: _tracking,
            decoration: const InputDecoration(labelText: 'Measured as'),
            items: [
              for (final t in TrackingType.values)
                DropdownMenuItem(value: t, child: Text(t.label)),
            ],
            onChanged: (value) => setState(() => _tracking = value!),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<MuscleGroup>(
            initialValue: _muscle,
            decoration: const InputDecoration(labelText: 'Main muscle group'),
            items: [
              for (final m in MuscleGroup.values)
                DropdownMenuItem(value: m, child: Text(m.label)),
            ],
            onChanged: (value) => setState(() => _muscle = value!),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Equipment>(
            initialValue: _equipment,
            decoration: const InputDecoration(labelText: 'Equipment'),
            items: [
              for (final e in Equipment.values)
                DropdownMenuItem(value: e, child: Text(e.label)),
            ],
            onChanged: (value) => setState(() => _equipment = value!),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _instructions,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Instructions (optional)'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.error)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('Save exercise'),
          ),
        ],
      ),
    );
  }
}

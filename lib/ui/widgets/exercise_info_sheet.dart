import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/data/repositories/exercise_repository.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/validation_exception.dart';
import 'package:fithubz/ui/widgets/feedback.dart';
import 'package:fithubz/ui/widgets/icon_badge.dart';

/// Shows the details and instructions of an exercise in a bottom sheet.
Future<void> showExerciseInfo(BuildContext context, Exercise exercise) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ExerciseInfoSheet(exercise: exercise),
  );
}

class _ExerciseInfoSheet extends StatelessWidget {
  const _ExerciseInfoSheet({required this.exercise});

  final Exercise exercise;

  Future<void> _delete(BuildContext context) async {
    final repository = context.read<ExerciseRepository>();
    final confirmed = await confirmAction(
      context,
      title: 'Delete exercise?',
      message: '"${exercise.name}" will be removed from your library.',
    );
    if (!confirmed || !context.mounted) return;
    try {
      await repository.deleteCustom(exercise);
      if (!context.mounted) return;
      Navigator.pop(context);
      showMessage(context, '"${exercise.name}" deleted');
    } on ValidationException catch (e) {
      if (context.mounted) showMessage(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBadge(categoryIcon(exercise.category)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    exercise.name,
                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(exercise.category.label),
                _InfoChip(exercise.primaryMuscle.label),
                _InfoChip(exercise.equipment.label),
                _InfoChip(exercise.trackingType.label),
                if (exercise.isCustom) const _InfoChip('Custom'),
              ],
            ),
            const SizedBox(height: 20),
            Text('How to', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(
              exercise.instructions.isEmpty ? 'No instructions yet.' : exercise.instructions,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.5),
            ),
            if (exercise.isCustom) ...[
              const SizedBox(height: 20),
              TextButton.icon(
                onPressed: () => _delete(context),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete exercise'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}

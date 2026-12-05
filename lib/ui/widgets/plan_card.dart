import 'package:flutter/material.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/core/utils/weekdays.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/ui/widgets/exercise_thumb.dart';

/// A card that shows the most important facts of a plan,
/// with a teal arrow button like in the design.
class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, this.onTap, this.action});

  final WorkoutPlan plan;
  final VoidCallback? onTap;

  /// Replaces the arrow, e.g. with an "add" button for templates.
  final Widget? action;

  /// The most common category in the plan, used for the thumbnail.
  static ExerciseCategory mainCategory(WorkoutPlan plan) {
    if (plan.exercises.isEmpty) return ExerciseCategory.strength;
    final counts = <ExerciseCategory, int>{};
    for (final e in plan.exercises) {
      counts.update(e.exercise.category, (n) => n + 1, ifAbsent: () => 1);
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ExerciseThumb(category: mainCategory(plan), size: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.goal.label.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentBright,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plan.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${plan.durationMinutes} min · ${plan.exercises.length} exercises'
                      '${plan.weekdays.isEmpty ? '' : ' · ${formatWeekdays(plan.weekdays)}'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              action ?? const ArrowButton(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The small teal circle with an arrow.
class ArrowButton extends StatelessWidget {
  const ArrowButton({super.key, this.icon = Icons.arrow_forward, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final circle = Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
      child: Icon(icon, size: 20, color: AppColors.onAccent),
    );
    if (onTap == null) return circle;
    return InkResponse(onTap: onTap, radius: 24, child: circle);
  }
}

/// Seven small circles M T W T F S S, highlighted on scheduled days.
class WeekdayDots extends StatelessWidget {
  const WeekdayDots({super.key, required this.selected});

  final Set<int> selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var day = 1; day <= 7; day++)
          Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.only(right: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected.contains(day) ? AppColors.accent : AppColors.surfaceHigh,
            ),
            child: Text(
              weekdayLetter(day),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: selected.contains(day) ? AppColors.onAccent : AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/core/utils/weekdays.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/ui/widgets/icon_badge.dart';

/// A card that shows the most important facts of a plan.
class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, this.onTap, this.trailing});

  final WorkoutPlan plan;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IconBadge(goalIcon(plan.goal)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.name,
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${plan.goal.label} · ${plan.durationMinutes} min · '
                      '${plan.exercises.length} exercises',
                      style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                    ),
                    if (plan.weekdays.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      WeekdayDots(selected: plan.weekdays),
                    ],
                  ],
                ),
              ),
              trailing ?? const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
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
              color: selected.contains(day)
                  ? AppColors.accent.withValues(alpha: 0.2)
                  : AppColors.surfaceHigh,
            ),
            child: Text(
              weekdayLetter(day),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: selected.contains(day) ? AppColors.accent : AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

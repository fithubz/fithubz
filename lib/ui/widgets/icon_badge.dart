import 'package:flutter/material.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/domain/models/enums.dart';

/// An icon in a softly tinted circle.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.size = 22});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(size * 0.45),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: AppColors.accentBright, size: size),
    );
  }
}

IconData categoryIcon(ExerciseCategory category) => switch (category) {
      ExerciseCategory.strength => Icons.fitness_center,
      ExerciseCategory.bodyweight => Icons.accessibility_new,
      ExerciseCategory.plyometrics => Icons.bolt,
      ExerciseCategory.isometric => Icons.timer_outlined,
      ExerciseCategory.cardio => Icons.favorite_outline,
      ExerciseCategory.running => Icons.directions_run,
      ExerciseCategory.hiit => Icons.local_fire_department_outlined,
      ExerciseCategory.yoga => Icons.self_improvement,
      ExerciseCategory.pilates => Icons.spa_outlined,
      ExerciseCategory.mobility => Icons.accessibility,
      ExerciseCategory.ballSports => Icons.sports_soccer,
      ExerciseCategory.racketSports => Icons.sports_tennis,
      ExerciseCategory.waterSports => Icons.pool,
      ExerciseCategory.winterSports => Icons.downhill_skiing,
      ExerciseCategory.combatSports => Icons.sports_mma,
      ExerciseCategory.dance => Icons.music_note,
      ExerciseCategory.outdoor => Icons.terrain,
    };

IconData goalIcon(TrainingGoal goal) => switch (goal) {
      TrainingGoal.strength => Icons.fitness_center,
      TrainingGoal.muscleGain => Icons.trending_up,
      TrainingGoal.endurance => Icons.directions_run,
      TrainingGoal.fatLoss => Icons.local_fire_department_outlined,
      TrainingGoal.mobility => Icons.self_improvement,
      TrainingGoal.general => Icons.bolt,
    };

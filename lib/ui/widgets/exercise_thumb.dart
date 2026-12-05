import 'package:flutter/material.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/ui/widgets/icon_badge.dart';

/// A square tile with the icon of an exercise category.
///
/// Used where fitness apps show a photo of the exercise. Each category has
/// its own tint, so the lists are easy to scan.
class ExerciseThumb extends StatelessWidget {
  const ExerciseThumb({super.key, required this.category, this.size = 52});

  final ExerciseCategory category;
  final double size;

  static Color tintOf(ExerciseCategory category) => switch (category) {
        ExerciseCategory.strength => AppColors.accentBright,
        ExerciseCategory.bodyweight => const Color(0xFF7CE0C3),
        ExerciseCategory.plyometrics => const Color(0xFFFFC857),
        ExerciseCategory.isometric => const Color(0xFF8AB4FF),
        ExerciseCategory.cardio => const Color(0xFFFF7A8A),
        ExerciseCategory.running => const Color(0xFFFF9F5A),
        ExerciseCategory.hiit => const Color(0xFFFF6B6B),
        ExerciseCategory.yoga => const Color(0xFFC3A6FF),
        ExerciseCategory.pilates => const Color(0xFFF4A6D7),
        ExerciseCategory.mobility => const Color(0xFF6FD6FF),
        ExerciseCategory.ballSports => const Color(0xFFFFD166),
        ExerciseCategory.racketSports => const Color(0xFFB8E986),
        ExerciseCategory.waterSports => const Color(0xFF4FC3F7),
        ExerciseCategory.winterSports => const Color(0xFFB3E5FC),
        ExerciseCategory.combatSports => const Color(0xFFFF8A80),
        ExerciseCategory.dance => const Color(0xFFE1A6FF),
        ExerciseCategory.outdoor => const Color(0xFF9CCC65),
      };

  @override
  Widget build(BuildContext context) {
    final tint = tintOf(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: LinearGradient(
          colors: [tint.withValues(alpha: 0.28), tint.withValues(alpha: 0.06)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(categoryIcon(category), color: tint, size: size * 0.48),
    );
  }
}

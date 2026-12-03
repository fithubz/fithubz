import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/models/exercise_target.dart';

/// One exercise inside a plan: which [exercise], how much ([target]),
/// and how long to rest between sets.
///
/// This is the "PlanUebung" from the assignment. Its position in the plan
/// is its index in [WorkoutPlan.exercises].
class PlanExercise {
  const PlanExercise({
    required this.exercise,
    required this.target,
    this.restSeconds = 90,
    this.notes = '',
  });

  final Exercise exercise;
  final ExerciseTarget target;
  final int restSeconds;
  final String notes;

  @override
  String toString() => '${exercise.name}: ${target.describe()}';
}

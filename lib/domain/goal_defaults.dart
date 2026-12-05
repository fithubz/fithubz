import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/models/exercise_target.dart';

/// Sensible starting values for each training goal.
///
/// The goal is chosen first when creating a plan. Every exercise added
/// afterwards gets sets, reps, time and rest that fit that goal, so the
/// user only has to adjust them instead of typing everything.
abstract final class GoalDefaults {
  /// Short explanation shown when choosing a goal.
  static String description(TrainingGoal goal) => switch (goal) {
        TrainingGoal.strength => 'Heavy weights, few reps, long rest. Get stronger.',
        TrainingGoal.muscleGain => 'Moderate weights, 8–12 reps. Build muscle.',
        TrainingGoal.endurance => 'Light weights, many reps, short rest. Last longer.',
        TrainingGoal.fatLoss => 'Fast circuits and intervals. Burn calories.',
        TrainingGoal.mobility => 'Stretching, yoga and control. Move better.',
        TrainingGoal.general => 'A bit of everything. Stay fit and healthy.',
      };

  /// Typical session length in minutes.
  static int durationMinutes(TrainingGoal goal) => switch (goal) {
        TrainingGoal.strength || TrainingGoal.muscleGain => 60,
        TrainingGoal.endurance || TrainingGoal.general => 45,
        TrainingGoal.fatLoss => 35,
        TrainingGoal.mobility => 25,
      };

  /// Starting target and rest for [exercise] in a plan with [goal].
  static ({ExerciseTarget target, int restSeconds}) forExercise(
    TrainingGoal goal,
    Exercise exercise,
  ) =>
      switch (exercise.trackingType) {
        TrackingType.reps => _reps(goal),
        TrackingType.timed => _timed(goal),
        TrackingType.cardio => (target: _cardio(goal), restSeconds: 0),
        TrackingType.intervals => (target: _intervals(goal), restSeconds: 0),
      };

  static ({ExerciseTarget target, int restSeconds}) _reps(TrainingGoal goal) {
    final (sets, reps, rest) = switch (goal) {
      TrainingGoal.strength => (5, 5, 180),
      TrainingGoal.muscleGain => (4, 10, 90),
      TrainingGoal.endurance => (3, 15, 45),
      TrainingGoal.fatLoss => (3, 12, 30),
      TrainingGoal.mobility => (2, 10, 30),
      TrainingGoal.general => (3, 10, 60),
    };
    return (target: RepsTarget.uniform(sets: sets, reps: reps), restSeconds: rest);
  }

  static ({ExerciseTarget target, int restSeconds}) _timed(TrainingGoal goal) {
    final (sets, seconds, rest) = switch (goal) {
      TrainingGoal.strength => (3, 30, 60),
      TrainingGoal.endurance => (3, 60, 30),
      TrainingGoal.mobility => (2, 45, 15),
      _ => (3, 40, 45),
    };
    return (target: TimedTarget.uniform(sets: sets, seconds: seconds), restSeconds: rest);
  }

  static CardioTarget _cardio(TrainingGoal goal) => switch (goal) {
        TrainingGoal.endurance => const CardioTarget(minutes: 40),
        TrainingGoal.fatLoss => const CardioTarget(minutes: 30),
        _ => const CardioTarget(minutes: 20),
      };

  static IntervalTarget _intervals(TrainingGoal goal) => switch (goal) {
        TrainingGoal.fatLoss => const IntervalTarget(rounds: 10, workSeconds: 30, restSeconds: 15),
        TrainingGoal.endurance => const IntervalTarget(rounds: 8, workSeconds: 60, restSeconds: 30),
        _ => const IntervalTarget(rounds: 8, workSeconds: 20, restSeconds: 10),
      };
}

import 'package:flutter_test/flutter_test.dart';

import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/models/exercise_target.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/domain/validation_exception.dart';

// Test exercises, one per tracking type.
const benchPress = Exercise(
  id: 1,
  name: 'Bench Press',
  category: ExerciseCategory.strength,
  trackingType: TrackingType.reps,
  primaryMuscle: MuscleGroup.chest,
  equipment: Equipment.barbell,
);
const pullUp = Exercise(
  id: 2,
  name: 'Pull-up',
  category: ExerciseCategory.bodyweight,
  trackingType: TrackingType.reps,
  primaryMuscle: MuscleGroup.back,
  equipment: Equipment.pullUpBar,
);
const plank = Exercise(
  id: 3,
  name: 'Plank',
  category: ExerciseCategory.isometric,
  trackingType: TrackingType.timed,
  primaryMuscle: MuscleGroup.core,
);
const run = Exercise(
  id: 4,
  name: 'Easy Run',
  category: ExerciseCategory.running,
  trackingType: TrackingType.cardio,
  primaryMuscle: MuscleGroup.cardiovascular,
);
const tabata = Exercise(
  id: 5,
  name: 'Burpee Tabata',
  category: ExerciseCategory.hiit,
  trackingType: TrackingType.intervals,
  primaryMuscle: MuscleGroup.fullBody,
);

/// A builder with a name and three valid exercises.
WorkoutPlanBuilder validBuilder() => WorkoutPlanBuilder()
    .setName('Upper Body')
    .addRepsExercise(benchPress, sets: 4, reps: 8, weightKg: 50)
    .addRepsExercise(pullUp, sets: 3, reps: 5, weightKg: -20)
    .addTimedExercise(plank, sets: 3, seconds: 45);

Matcher throwsValidation(String messagePart) => throwsA(
      isA<ValidationException>()
          .having((e) => e.message, 'message', contains(messagePart)),
    );

void main() {
  group('build()', () {
    test('creates a valid plan with chained calls', () {
      final plan = validBuilder()
          .setGoal(TrainingGoal.strength)
          .setDuration(55)
          .scheduleOn(DateTime.monday)
          .scheduleOn(DateTime.thursday)
          .build();

      expect(plan.name, 'Upper Body');
      expect(plan.goal, TrainingGoal.strength);
      expect(plan.durationMinutes, 55);
      expect(plan.exercises, hasLength(3));
      expect(plan.weekdays, {DateTime.monday, DateTime.thursday});
      expect(plan.isScheduledOn(DateTime.monday), isTrue);
      expect(plan.muscleGroups, {MuscleGroup.chest, MuscleGroup.back, MuscleGroup.core});
    });

    test('rejects a plan without a name', () {
      final builder = WorkoutPlanBuilder()
          .setName('   ')
          .addRepsExercise(benchPress, sets: 3, reps: 10)
          .addRepsExercise(pullUp, sets: 3, reps: 5)
          .addTimedExercise(plank, sets: 3, seconds: 30);

      expect(builder.build, throwsValidation('name'));
    });

    test('rejects a plan with fewer than 3 exercises', () {
      final builder = WorkoutPlanBuilder()
          .setName('Too short')
          .addRepsExercise(benchPress, sets: 3, reps: 10)
          .addTimedExercise(plank, sets: 3, seconds: 30);

      expect(builder.build, throwsValidation('at least 3'));
    });

    test('built plan cannot be changed', () {
      final plan = validBuilder().build();

      expect(() => plan.exercises.removeAt(0), throwsUnsupportedError);
      expect(() => plan.weekdays.add(1), throwsUnsupportedError);
    });
  });

  group('validation while adding', () {
    test('rejects a target that does not fit the exercise', () {
      expect(
        () => WorkoutPlanBuilder().addRepsExercise(plank, sets: 3, reps: 10),
        throwsValidation('Plank is measured as'),
      );
      expect(
        () => WorkoutPlanBuilder().addTimedExercise(run, sets: 1, seconds: 60),
        throwsValidation('Easy Run'),
      );
    });

    test('rejects out-of-range values', () {
      final builder = WorkoutPlanBuilder();
      expect(() => builder.addRepsExercise(benchPress, sets: 0, reps: 10),
          throwsValidation('Sets'));
      expect(() => builder.addTimedExercise(plank, sets: 3, seconds: 0),
          throwsValidation('Seconds'));
      expect(() => builder.addCardioExercise(run, minutes: 30, distanceKm: -1),
          throwsValidation('Distance'));
      expect(() => builder.setDuration(0), throwsValidation('Duration'));
      expect(() => builder.scheduleOn(8), throwsValidation('Weekday'));
    });

    test('supports all exercise types', () {
      final plan = WorkoutPlanBuilder()
          .setName('Hybrid')
          .addRepsExercise(benchPress, sets: 3, reps: 10, weightKg: 40)
          .addTimedExercise(plank, sets: 2, seconds: 60)
          .addCardioExercise(run, minutes: 30, distanceKm: 5)
          .addIntervalExercise(tabata, rounds: 8, workSeconds: 20, restSeconds: 10)
          .build();

      expect(plan.exercises.map((e) => e.target.describe()), [
        '3 × 10 @ 40 kg',
        '2 × 1 min',
        '30 min · 5 km',
        '8 rounds · 20 s on / 10 s off',
      ]);
    });
  });

  group('editing', () {
    test('toBuilder() keeps all values and builds a new plan', () {
      final original = validBuilder().scheduleOn(DateTime.friday).build();

      final edited = original
          .toBuilder()
          .setName('Upper Body v2')
          .removeExerciseAt(2)
          .addCardioExercise(run, minutes: 20)
          .build();

      expect(edited.name, 'Upper Body v2');
      expect(edited.weekdays, {DateTime.friday});
      expect(edited.exercises.last.exercise, run);
      // The original plan is unchanged.
      expect(original.name, 'Upper Body');
      expect(original.exercises.last.exercise, plank);
    });

    test('moveExercise() changes the order', () {
      final plan = validBuilder().moveExercise(2, 0).build();

      expect(plan.exercises.map((e) => e.exercise.name),
          ['Plank', 'Bench Press', 'Pull-up']);
    });

    test('replaceExerciseAt() updates sets and reps', () {
      final plan = validBuilder()
          .replaceExerciseAt(0, RepsTarget.uniform(sets: 5, reps: 5, weightKg: 60))
          .build();

      expect(plan.exercises.first.target.describe(), '5 × 5 @ 60 kg');
    });
  });

  group('describe()', () {
    test('shows assisted weight', () {
      expect(RepsTarget.uniform(sets: 3, reps: 5, weightKg: -20).describe(),
          '3 × 5 (−20 kg assist)');
    });

    test('shows sets with different reps and weights', () {
      final target = RepsTarget(const [
        RepsSet(reps: 12, weightKg: 20),
        RepsSet(reps: 10, weightKg: 22.5),
        RepsSet(reps: 8, weightKg: 25),
      ]);
      expect(target.describe(), '3 sets · 12/10/8 reps · 20–25 kg');
      expect(TimedTarget(const [30, 45]).describe(), '2 sets · 30 s / 45 s');
    });

    test('formats seconds', () {
      expect(formatSeconds(45), '45 s');
      expect(formatSeconds(90), '1:30 min');
      expect(formatSeconds(120), '2 min');
    });
  });

  group('per-set editing', () {
    test('addSet copies the last set, removeSet and updateSet work', () {
      var target = RepsTarget.uniform(sets: 2, reps: 10, weightKg: 40);
      target = target.addSet();
      expect(target.setCount, 3);
      expect(target.sets.last, const RepsSet(reps: 10, weightKg: 40));

      target = target.updateSet(2, const RepsSet(reps: 6, weightKg: 50)).removeSet(0);
      expect(target.sets, const [RepsSet(reps: 10, weightKg: 40), RepsSet(reps: 6, weightKg: 50)]);
    });

    test('a target without sets is invalid', () {
      expect(
        () => WorkoutPlanBuilder().addExercise(benchPress, RepsTarget(const [])),
        throwsValidation('Sets'),
      );
    });
  });

  group('goal defaults', () {
    test('exercises get values that fit the goal', () {
      final plan = WorkoutPlanBuilder()
          .setName('Strength')
          .setGoal(TrainingGoal.strength)
          .addExerciseWithGoalDefaults(benchPress)
          .addExerciseWithGoalDefaults(plank)
          .addExerciseWithGoalDefaults(run)
          .build();

      expect(plan.exercises[0].target.describe(), '5 × 5');
      expect(plan.exercises[0].restSeconds, 180);
      expect(plan.exercises[1].target.describe(), '3 × 30 s');
      expect(plan.exercises[2].target.describe(), '20 min');
    });

    test('a different goal gives different values', () {
      final plan = WorkoutPlanBuilder()
          .setName('Endurance')
          .setGoal(TrainingGoal.endurance)
          .addExerciseWithGoalDefaults(benchPress)
          .addExerciseWithGoalDefaults(plank)
          .addExerciseWithGoalDefaults(tabata)
          .build();

      expect(plan.exercises[0].target.describe(), '3 × 15');
      expect(plan.exercises[1].target.describe(), '3 × 1 min');
      expect(plan.exercises[2].target.describe(), '8 rounds · 1 min on / 30 s off');
    });
  });
}

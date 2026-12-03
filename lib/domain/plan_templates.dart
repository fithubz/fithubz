import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/models/workout_plan.dart';

/// Ready-made training plans (the "Director" of the Builder pattern).
///
/// The Director knows *what* to build (which exercises, sets and reps),
/// the [WorkoutPlanBuilder] knows *how* to build a valid plan.
/// The user can add a template to their own plans and then edit it.
class PlanTemplates {
  /// [library] are the exercises from the database (with their ids).
  PlanTemplates(Iterable<Exercise> library)
      : _byName = {for (final e in library) e.name: e};

  final Map<String, Exercise> _byName;

  Exercise _ex(String name) {
    final exercise = _byName[name];
    if (exercise == null) {
      throw StateError('Exercise "$name" is missing from the library');
    }
    return exercise;
  }

  /// All templates, in the order they are shown in the app.
  List<WorkoutPlan> all() => [
        fullBodyBeginner(),
        pushDay(),
        pullDay(),
        legDay(),
        coreBlast(),
        hiitBurn(),
        runAndStrength(),
        yogaFlow(),
        pilatesCore(),
        mobilityReset(),
      ];

  WorkoutPlan fullBodyBeginner() => WorkoutPlanBuilder()
      .setName('Full Body Beginner')
      .setGoal(TrainingGoal.general)
      .setDuration(40)
      .setDescription('A simple full-body session to build a base. 2–3 times per week.')
      .addRepsExercise(_ex('Goblet Squat'), sets: 3, reps: 10, weightKg: 8)
      .addRepsExercise(_ex('Push-up'), sets: 3, reps: 8)
      .addRepsExercise(_ex('Inverted Row'), sets: 3, reps: 8)
      .addRepsExercise(_ex('Glute Bridge'), sets: 3, reps: 12)
      .addTimedExercise(_ex('Plank'), sets: 3, seconds: 30)
      .build();

  WorkoutPlan pushDay() => WorkoutPlanBuilder()
      .setName('Push Day')
      .setGoal(TrainingGoal.muscleGain)
      .setDuration(60)
      .setDescription('Chest, shoulders and triceps.')
      .addRepsExercise(_ex('Bench Press'), sets: 4, reps: 8, weightKg: 40, restSeconds: 120)
      .addRepsExercise(_ex('Incline Dumbbell Press'), sets: 3, reps: 10, weightKg: 14)
      .addRepsExercise(_ex('Overhead Press'), sets: 3, reps: 8, weightKg: 25)
      .addRepsExercise(_ex('Lateral Raise'), sets: 3, reps: 12, weightKg: 5, restSeconds: 60)
      .addRepsExercise(_ex('Triceps Pushdown'), sets: 3, reps: 12, weightKg: 15, restSeconds: 60)
      .build();

  WorkoutPlan pullDay() => WorkoutPlanBuilder()
      .setName('Pull Day')
      .setGoal(TrainingGoal.muscleGain)
      .setDuration(60)
      .setDescription('Back and biceps, including pull-up progress.')
      .addRepsExercise(_ex('Deadlift'), sets: 3, reps: 5, weightKg: 60, restSeconds: 180)
      .addRepsExercise(_ex('Band-Assisted Pull-up'), sets: 3, reps: 6, weightKg: -20, restSeconds: 120)
      .addRepsExercise(_ex('Barbell Row'), sets: 3, reps: 8, weightKg: 35)
      .addRepsExercise(_ex('Face Pull'), sets: 3, reps: 15, weightKg: 10, restSeconds: 60)
      .addRepsExercise(_ex('Bicep Curl'), sets: 3, reps: 12, weightKg: 8, restSeconds: 60)
      .build();

  WorkoutPlan legDay() => WorkoutPlanBuilder()
      .setName('Leg Day')
      .setGoal(TrainingGoal.strength)
      .setDuration(60)
      .setDescription('Quads, hamstrings, glutes and calves.')
      .addRepsExercise(_ex('Back Squat'), sets: 4, reps: 6, weightKg: 50, restSeconds: 180)
      .addRepsExercise(_ex('Romanian Deadlift'), sets: 3, reps: 8, weightKg: 40, restSeconds: 120)
      .addRepsExercise(_ex('Walking Lunge'), sets: 3, reps: 10, weightKg: 8)
      .addRepsExercise(_ex('Hip Thrust'), sets: 3, reps: 10, weightKg: 40)
      .addRepsExercise(_ex('Calf Raise'), sets: 4, reps: 15, weightKg: 30, restSeconds: 60)
      .build();

  WorkoutPlan coreBlast() => WorkoutPlanBuilder()
      .setName('Core Blast')
      .setGoal(TrainingGoal.general)
      .setDuration(20)
      .setDescription('A short core session to add after any workout.')
      .addTimedExercise(_ex('Plank'), sets: 3, seconds: 45)
      .addTimedExercise(_ex('Side Plank'), sets: 2, seconds: 30)
      .addRepsExercise(_ex('Hanging Knee Raise'), sets: 3, reps: 10)
      .addRepsExercise(_ex('Russian Twist'), sets: 3, reps: 20, restSeconds: 45)
      .addTimedExercise(_ex('Hollow Body Hold'), sets: 3, seconds: 20)
      .build();

  WorkoutPlan hiitBurn() => WorkoutPlanBuilder()
      .setName('HIIT Burn')
      .setGoal(TrainingGoal.fatLoss)
      .setDuration(25)
      .setDescription('Short and intense intervals. Rest 1–2 minutes between blocks.')
      .addIntervalExercise(_ex('Burpee Tabata'), rounds: 8, workSeconds: 20, restSeconds: 10)
      .addIntervalExercise(_ex('Jumping Jacks Intervals'), rounds: 8, workSeconds: 30, restSeconds: 15)
      .addIntervalExercise(_ex('Mountain Climber Intervals'), rounds: 8, workSeconds: 20, restSeconds: 10)
      .addRepsExercise(_ex('Jump Squat'), sets: 3, reps: 12, restSeconds: 60)
      .build();

  WorkoutPlan runAndStrength() => WorkoutPlanBuilder()
      .setName('Run + Strength')
      .setGoal(TrainingGoal.endurance)
      .setDuration(50)
      .setDescription('An easy run followed by a short bodyweight circuit.')
      .addCardioExercise(_ex('Easy Run'), minutes: 30, distanceKm: 4.5)
      .addRepsExercise(_ex('Push-up'), sets: 3, reps: 8, restSeconds: 60)
      .addRepsExercise(_ex('Bodyweight Squat'), sets: 3, reps: 15, restSeconds: 60)
      .addTimedExercise(_ex('Plank'), sets: 2, seconds: 45)
      .build();

  WorkoutPlan yogaFlow() => WorkoutPlanBuilder()
      .setName('Yoga Flow')
      .setGoal(TrainingGoal.mobility)
      .setDuration(25)
      .setDescription('A calm flow for flexibility and recovery days.')
      .addRepsExercise(_ex('Sun Salutation'), sets: 1, reps: 3, restSeconds: 0)
      .addTimedExercise(_ex('Downward Dog'), sets: 3, seconds: 30, restSeconds: 10)
      .addTimedExercise(_ex('Warrior II'), sets: 2, seconds: 45, restSeconds: 10)
      .addTimedExercise(_ex('Pigeon Pose'), sets: 2, seconds: 60, restSeconds: 10)
      .addTimedExercise(_ex("Child's Pose"), sets: 1, seconds: 90, restSeconds: 0)
      .build();

  WorkoutPlan pilatesCore() => WorkoutPlanBuilder()
      .setName('Pilates Core')
      .setGoal(TrainingGoal.general)
      .setDuration(30)
      .setDescription('Classic mat pilates for core control.')
      .addRepsExercise(_ex('The Hundred'), sets: 1, reps: 100, restSeconds: 30)
      .addRepsExercise(_ex('Roll-up'), sets: 2, reps: 8, restSeconds: 30)
      .addRepsExercise(_ex('Single Leg Stretch'), sets: 2, reps: 10, restSeconds: 30)
      .addRepsExercise(_ex('Swimming'), sets: 3, reps: 20, restSeconds: 30)
      .addRepsExercise(_ex('Pilates Teaser'), sets: 2, reps: 5, restSeconds: 30)
      .build();

  WorkoutPlan mobilityReset() => WorkoutPlanBuilder()
      .setName('Mobility Reset')
      .setGoal(TrainingGoal.mobility)
      .setDuration(20)
      .setDescription('Loosen up hips, back and shoulders. Great on rest days.')
      .addRepsExercise(_ex('Cat-Cow'), sets: 2, reps: 10, restSeconds: 0)
      .addRepsExercise(_ex("World's Greatest Stretch"), sets: 2, reps: 5, restSeconds: 0)
      .addTimedExercise(_ex('Hip Flexor Stretch'), sets: 2, seconds: 45, restSeconds: 0)
      .addTimedExercise(_ex('Hamstring Stretch'), sets: 2, seconds: 45, restSeconds: 0)
      .addRepsExercise(_ex('Thoracic Rotation'), sets: 2, reps: 10, restSeconds: 0)
      .build();
}

import 'package:fithubz/domain/goal_defaults.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/models/exercise_target.dart';
import 'package:fithubz/domain/models/plan_exercise.dart';
import 'package:fithubz/domain/validation_exception.dart';

/// A finished, valid training plan (the "Product" of the Builder pattern).
///
/// The constructor is private (`WorkoutPlan._`), so code outside this file
/// cannot create a plan directly. Every plan has to be created through
/// [WorkoutPlanBuilder], which guarantees it is valid. All fields are
/// `final` and the lists are unmodifiable, so a plan never changes after
/// it was built. To edit a plan, use [toBuilder] and build a new one.
class WorkoutPlan {
  WorkoutPlan._({
    required this.id,
    required this.name,
    required this.goal,
    required this.durationMinutes,
    required this.description,
    required this.exercises,
    required this.weekdays,
  });

  /// The assignment requires at least three exercises per plan.
  static const minExercises = 3;
  static const maxNameLength = 60;

  /// Database id, `null` until the plan is saved.
  final int? id;
  final String name;
  final TrainingGoal goal;
  final int durationMinutes;
  final String description;

  /// The exercises in training order.
  final List<PlanExercise> exercises;

  /// Days of the week this plan is scheduled on
  /// (1 = Monday ... 7 = Sunday, like [DateTime.weekday]).
  final Set<int> weekdays;

  /// Opens a builder pre-filled with this plan, used for editing.
  WorkoutPlanBuilder toBuilder() => WorkoutPlanBuilder.fromPlan(this);

  bool isScheduledOn(int weekday) => weekdays.contains(weekday);

  /// All primary muscle groups trained by this plan.
  Set<MuscleGroup> get muscleGroups =>
      {for (final e in exercises) e.exercise.primaryMuscle};

  @override
  String toString() => 'WorkoutPlan($name, ${exercises.length} exercises)';
}

/// Builds a [WorkoutPlan] step by step (the "Builder" of the pattern).
///
/// Single values are checked as soon as they are set, rules about the whole
/// plan (name present, at least [WorkoutPlan.minExercises] exercises) are
/// checked in [build]. Every setter returns `this`, so calls can be chained:
///
/// ```dart
/// final plan = WorkoutPlanBuilder()
///     .setName('Push Day')
///     .setGoal(TrainingGoal.strength)
///     .addRepsExercise(benchPress, sets: 4, reps: 8, weightKg: 50)
///     .addRepsExercise(shoulderPress, sets: 3, reps: 10, weightKg: 20)
///     .addTimedExercise(plank, sets: 3, seconds: 45)
///     .build();
/// ```
class WorkoutPlanBuilder {
  /// Starts an empty plan.
  WorkoutPlanBuilder();

  /// Starts with all values of an existing [plan], used for editing.
  WorkoutPlanBuilder.fromPlan(WorkoutPlan plan)
      : _id = plan.id,
        _name = plan.name,
        _goal = plan.goal,
        _durationMinutes = plan.durationMinutes,
        _description = plan.description {
    _exercises.addAll(plan.exercises);
    _weekdays.addAll(plan.weekdays);
  }

  int? _id;
  String _name = '';
  TrainingGoal _goal = TrainingGoal.general;
  int _durationMinutes = 60;
  String _description = '';
  final List<PlanExercise> _exercises = [];
  final Set<int> _weekdays = {};

  // ---------------------------------------------------------------- getters
  // Read-only access so the editor screen can show the plan while it is
  // being built.

  String get name => _name;
  TrainingGoal get goal => _goal;
  int get durationMinutes => _durationMinutes;
  String get description => _description;
  List<PlanExercise> get exercises => List.unmodifiable(_exercises);
  Set<int> get weekdays => Set.unmodifiable(_weekdays);

  // ------------------------------------------------------------ plan values

  /// Sets the database id. Used by the repository after saving.
  WorkoutPlanBuilder setId(int? id) {
    _id = id;
    return this;
  }

  WorkoutPlanBuilder setName(String name) {
    _name = name.trim();
    return this;
  }

  WorkoutPlanBuilder setGoal(TrainingGoal goal) {
    _goal = goal;
    return this;
  }

  WorkoutPlanBuilder setDuration(int minutes) {
    if (minutes < 1 || minutes > 600) {
      throw const ValidationException('Duration must be between 1 and 600 minutes');
    }
    _durationMinutes = minutes;
    return this;
  }

  WorkoutPlanBuilder setDescription(String description) {
    _description = description.trim();
    return this;
  }

  // ------------------------------------------------------- weekly schedule

  /// Schedules the plan on a weekday (1 = Monday ... 7 = Sunday).
  WorkoutPlanBuilder scheduleOn(int weekday) {
    _checkWeekday(weekday);
    _weekdays.add(weekday);
    return this;
  }

  WorkoutPlanBuilder unscheduleFrom(int weekday) {
    _weekdays.remove(weekday);
    return this;
  }

  WorkoutPlanBuilder setWeekdays(Iterable<int> weekdays) {
    weekdays.forEach(_checkWeekday);
    _weekdays
      ..clear()
      ..addAll(weekdays);
    return this;
  }

  // -------------------------------------------------------------- exercises

  /// Adds any exercise with a matching [target].
  ///
  /// The target must fit the exercise: a plank (timed) cannot get
  /// "3 × 10 reps", a run (cardio) cannot get sets.
  WorkoutPlanBuilder addExercise(
    Exercise exercise,
    ExerciseTarget target, {
    int restSeconds = 90,
    String notes = '',
  }) {
    _exercises.add(_createEntry(exercise, target, restSeconds, notes));
    return this;
  }

  /// Adds [exercise] with sets, reps, time and rest that fit the plan's
  /// goal (see [GoalDefaults]). The user can adjust them afterwards.
  WorkoutPlanBuilder addExerciseWithGoalDefaults(Exercise exercise) {
    final defaults = GoalDefaults.forExercise(_goal, exercise);
    return addExercise(exercise, defaults.target, restSeconds: defaults.restSeconds);
  }

  /// Strength, bodyweight, plyometrics, pilates: sets x reps (+ weight).
  WorkoutPlanBuilder addRepsExercise(
    Exercise exercise, {
    required int sets,
    required int reps,
    double? weightKg,
    int restSeconds = 90,
  }) =>
      addExercise(
        exercise,
        RepsTarget.uniform(sets: sets, reps: reps, weightKg: weightKg),
        restSeconds: restSeconds,
      );

  /// Isometric, yoga, stretching: sets x seconds.
  WorkoutPlanBuilder addTimedExercise(
    Exercise exercise, {
    required int sets,
    required int seconds,
    int restSeconds = 30,
  }) =>
      addExercise(
        exercise,
        TimedTarget.uniform(sets: sets, seconds: seconds),
        restSeconds: restSeconds,
      );

  /// Running and other cardio: minutes (+ distance).
  WorkoutPlanBuilder addCardioExercise(
    Exercise exercise, {
    required int minutes,
    double? distanceKm,
  }) =>
      addExercise(
        exercise,
        CardioTarget(minutes: minutes, distanceKm: distanceKm),
        restSeconds: 0,
      );

  /// HIIT and Tabata: rounds of work and rest.
  WorkoutPlanBuilder addIntervalExercise(
    Exercise exercise, {
    required int rounds,
    required int workSeconds,
    required int restSeconds,
  }) =>
      addExercise(
        exercise,
        IntervalTarget(
          rounds: rounds,
          workSeconds: workSeconds,
          restSeconds: restSeconds,
        ),
        restSeconds: 0,
      );

  /// Replaces the exercise at [index], e.g. after the user edited the sets.
  WorkoutPlanBuilder replaceExerciseAt(
    int index,
    ExerciseTarget target, {
    int? restSeconds,
    String? notes,
  }) {
    _checkIndex(index);
    final old = _exercises[index];
    _exercises[index] = _createEntry(
      old.exercise,
      target,
      restSeconds ?? old.restSeconds,
      notes ?? old.notes,
    );
    return this;
  }

  WorkoutPlanBuilder removeExerciseAt(int index) {
    _checkIndex(index);
    _exercises.removeAt(index);
    return this;
  }

  /// Moves an exercise to another position (used for drag & drop).
  WorkoutPlanBuilder moveExercise(int from, int to) {
    _checkIndex(from);
    if (to < 0 || to > _exercises.length - 1) {
      throw const ValidationException('Invalid position');
    }
    final entry = _exercises.removeAt(from);
    _exercises.insert(to, entry);
    return this;
  }

  // ------------------------------------------------------------------ build

  /// Checks the whole plan and creates the finished [WorkoutPlan].
  ///
  /// Throws a [ValidationException] with a user-friendly message if the
  /// plan is not valid.
  WorkoutPlan build() {
    if (_name.isEmpty) {
      throw const ValidationException('Please enter a name for the plan');
    }
    if (_name.length > WorkoutPlan.maxNameLength) {
      throw const ValidationException(
        'The name can have at most ${WorkoutPlan.maxNameLength} characters',
      );
    }
    if (_exercises.length < WorkoutPlan.minExercises) {
      throw const ValidationException(
        'A plan needs at least ${WorkoutPlan.minExercises} exercises',
      );
    }

    return WorkoutPlan._(
      id: _id,
      name: _name,
      goal: _goal,
      durationMinutes: _durationMinutes,
      description: _description,
      exercises: List.unmodifiable(_exercises),
      weekdays: Set.unmodifiable(_weekdays),
    );
  }

  // ---------------------------------------------------------------- helpers

  PlanExercise _createEntry(
    Exercise exercise,
    ExerciseTarget target,
    int restSeconds,
    String notes,
  ) {
    if (target.trackingType != exercise.trackingType) {
      throw ValidationException(
        '${exercise.name} is measured as "${exercise.trackingType.label}", '
        'not "${target.trackingType.label}"',
      );
    }
    target.validate();
    if (restSeconds < 0 || restSeconds > 900) {
      throw const ValidationException('Rest must be between 0 and 900 seconds');
    }
    return PlanExercise(
      exercise: exercise,
      target: target,
      restSeconds: restSeconds,
      notes: notes.trim(),
    );
  }

  void _checkIndex(int index) {
    if (index < 0 || index >= _exercises.length) {
      throw const ValidationException('Invalid exercise position');
    }
  }

  void _checkWeekday(int weekday) {
    if (weekday < DateTime.monday || weekday > DateTime.sunday) {
      throw const ValidationException('Weekday must be between 1 and 7');
    }
  }
}

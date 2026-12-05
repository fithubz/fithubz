/// All enums of the FitHubz domain.
///
/// Each value has a [label] that is shown in the UI.
library;

/// What kind of training an exercise belongs to.
enum ExerciseCategory {
  strength('Strength', TrackingType.reps),
  bodyweight('Bodyweight', TrackingType.reps),
  plyometrics('Plyometrics', TrackingType.reps),
  isometric('Isometric', TrackingType.timed),
  cardio('Cardio', TrackingType.cardio),
  running('Running', TrackingType.cardio),
  hiit('HIIT', TrackingType.intervals),
  yoga('Yoga', TrackingType.timed),
  pilates('Pilates', TrackingType.reps),
  mobility('Mobility & Stretching', TrackingType.timed),

  // Sports (from the sports catalog), measured by time and distance.
  ballSports('Ball sports', TrackingType.cardio),
  racketSports('Racket sports', TrackingType.cardio),
  waterSports('Water sports', TrackingType.cardio),
  winterSports('Winter sports', TrackingType.cardio),
  combatSports('Combat sports', TrackingType.cardio),
  dance('Dance', TrackingType.cardio),
  outdoor('Outdoor', TrackingType.cardio);

  const ExerciseCategory(this.label, this.defaultTracking);

  final String label;

  /// Suggested tracking type when the user creates a custom exercise.
  final TrackingType defaultTracking;
}

/// How an exercise is measured.
enum TrackingType {
  /// Sets x reps, optionally with weight (strength, bodyweight, plyo, pilates).
  reps('Sets × reps'),

  /// Sets x seconds (planks, yoga poses, stretches).
  timed('Sets × time'),

  /// Duration and optional distance (running, cycling, rowing).
  cardio('Duration & distance'),

  /// Rounds of work and rest (HIIT, Tabata).
  intervals('Intervals');

  const TrackingType(this.label);

  final String label;
}

enum MuscleGroup {
  chest('Chest'),
  back('Back'),
  shoulders('Shoulders'),
  biceps('Biceps'),
  triceps('Triceps'),
  forearms('Forearms'),
  core('Core'),
  glutes('Glutes'),
  quads('Quadriceps'),
  hamstrings('Hamstrings'),
  calves('Calves'),
  fullBody('Full body'),
  cardiovascular('Heart & lungs');

  const MuscleGroup(this.label);

  final String label;
}

enum Equipment {
  none('No equipment'),
  barbell('Barbell'),
  dumbbell('Dumbbell'),
  kettlebell('Kettlebell'),
  machine('Machine'),
  cable('Cable'),
  band('Resistance band'),
  pullUpBar('Pull-up bar'),
  bench('Bench'),
  mat('Mat'),
  cardioMachine('Cardio machine');

  const Equipment(this.label);

  final String label;
}

/// The main goal of a training plan.
enum TrainingGoal {
  strength('Strength'),
  muscleGain('Muscle gain'),
  endurance('Endurance'),
  fatLoss('Fat loss'),
  mobility('Mobility'),
  general('General fitness');

  const TrainingGoal(this.label);

  final String label;
}

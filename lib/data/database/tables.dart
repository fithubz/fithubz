import 'package:drift/drift.dart';

import 'package:fithubz/domain/models/enums.dart';

// Drift turns each class into an SQLite table. The column getters describe
// the columns; Drift generates the SQL and the row classes from them.
//
// @DataClassName gives the generated row classes a different name, so they
// do not clash with the domain classes (Exercise, WorkoutPlan, ...).

/// The exercise library: built-in and custom exercises.
@DataClassName('ExerciseRow')
class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80).unique()();

  // Enums are stored as their name, e.g. 'strength'.
  TextColumn get category => textEnum<ExerciseCategory>()();
  TextColumn get trackingType => textEnum<TrackingType>()();
  TextColumn get primaryMuscle => textEnum<MuscleGroup>()();
  TextColumn get equipment => textEnum<Equipment>()();

  TextColumn get instructions => text().withDefault(const Constant(''))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
}

/// Training plans ("Trainingsplan" in the assignment).
@DataClassName('PlanRow')
class WorkoutPlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get goal => textEnum<TrainingGoal>()();
  IntColumn get durationMinutes => integer()();
  TextColumn get description => text().withDefault(const Constant(''))();

  /// Scheduled weekdays as text, e.g. "1,4" = Monday and Thursday.
  TextColumn get weekdays => text().withDefault(const Constant(''))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Link between plans and exercises ("PlanUebung" in the assignment).
///
/// The four kinds of targets (reps, timed, cardio, intervals) are stored in
/// one table: [trackingType] says which kind it is, and only the columns of
/// that kind are filled, the others stay NULL.
@DataClassName('PlanExerciseRow')
class PlanExercises extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Deleting a plan deletes its plan exercises too (ON DELETE CASCADE).
  IntColumn get planId =>
      integer().references(WorkoutPlans, #id, onDelete: KeyAction.cascade)();

  /// An exercise that is used in a plan cannot be deleted (no cascade).
  IntColumn get exerciseId => integer().references(Exercises, #id)();

  /// Order inside the plan, starting at 0.
  IntColumn get position => integer()();

  TextColumn get trackingType => textEnum<TrackingType>()();

  // reps + timed
  IntColumn get sets => integer().nullable()();
  // reps
  IntColumn get reps => integer().nullable()();
  RealColumn get weightKg => real().nullable()();
  // timed
  IntColumn get seconds => integer().nullable()();
  // cardio
  IntColumn get minutes => integer().nullable()();
  RealColumn get distanceKm => real().nullable()();
  // intervals
  IntColumn get rounds => integer().nullable()();
  IntColumn get workSeconds => integer().nullable()();
  IntColumn get intervalRestSeconds => integer().nullable()();

  /// Rest between sets.
  IntColumn get restSeconds => integer().withDefault(const Constant(90))();
  TextColumn get notes => text().withDefault(const Constant(''))();
}

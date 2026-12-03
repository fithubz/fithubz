import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:fithubz/data/database/tables.dart';
import 'package:fithubz/data/seed/exercise_seed.dart';
import 'package:fithubz/domain/models/enums.dart';

// The generated code (created by `dart run build_runner build`).
part 'app_database.g.dart';

/// The local SQLite database of FitHubz.
///
/// The file is stored in the app's private folder on the phone, or in the
/// user's app data folder on Windows, and survives restarts.
@DriftDatabase(tables: [Exercises, WorkoutPlans, PlanExercises])
class AppDatabase extends _$AppDatabase {
  /// Opens the real database file. Tests pass an in-memory database instead.
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'fithubz'));

  /// Increase this when the tables change, and add a step to [migration].
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedExercises();
        },
        beforeOpen: (details) async {
          // SQLite ignores foreign keys unless they are switched on.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Fills the exercise library on the very first start.
  Future<void> _seedExercises() async {
    await batch((b) {
      b.insertAll(exercises, [
        for (final e in exerciseSeed)
          ExercisesCompanion.insert(
            name: e.name,
            category: e.category,
            trackingType: e.trackingType,
            primaryMuscle: e.primaryMuscle,
            equipment: e.equipment,
            instructions: Value(e.instructions),
          ),
      ]);
    });
  }
}

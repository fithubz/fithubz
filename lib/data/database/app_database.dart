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
@DriftDatabase(
  tables: [Exercises, WorkoutPlans, PlanExercises, PlanExerciseSets, Activities],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the real database file. Tests pass an in-memory database instead.
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'fithubz'));

  /// Version history:
  /// 1 - exercises, plans, plan exercises (sets x reps in one row)
  /// 2 - every set is its own row in plan_exercise_sets
  /// 3 - activities (history) and sports in the exercise library
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedExercises();
        },
        onUpgrade: (m, from, to) async {
          await customStatement('PRAGMA foreign_keys = OFF');
          if (from < 2) await _migrateToV2(m);
          if (from < 3) await m.createTable(activities);
          // New built-in exercises (e.g. sports) are added on every update.
          await _insertMissingExercises();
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

  /// Adds built-in exercises that are not in the database yet, e.g. after
  /// an update added new ones. Existing exercises are not touched.
  Future<void> _insertMissingExercises() async {
    final existing = {
      for (final row in await select(exercises).get()) row.name.toLowerCase(),
    };
    final missing = [
      for (final e in exerciseSeed)
        if (!existing.contains(e.name.toLowerCase())) e,
    ];
    if (missing.isEmpty) return;
    await batch((b) {
      b.insertAll(exercises, [
        for (final e in missing)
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

  /// Version 1 stored "3 × 10 @ 40 kg" as sets = 3, reps = 10, weight = 40
  /// in plan_exercises. Version 2 stores one row per set. Existing plans
  /// are converted, so no data is lost when the app is updated.
  Future<void> _migrateToV2(Migrator m) async {
    await m.createTable(planExerciseSets);

    final oldRows = await customSelect(
      'SELECT id, tracking_type, sets, reps, weight_kg, seconds FROM plan_exercises',
    ).get();
    for (final row in oldRows) {
      final type = row.read<String>('tracking_type');
      if (type != TrackingType.reps.name && type != TrackingType.timed.name) continue;
      final setCount = row.readNullable<int>('sets') ?? 1;
      for (var i = 0; i < setCount; i++) {
        await into(planExerciseSets).insert(
          PlanExerciseSetsCompanion.insert(
            planExerciseId: row.read<int>('id'),
            setIndex: i,
            reps: Value(row.readNullable<int>('reps')),
            weightKg: Value(row.readNullable<double>('weight_kg')),
            seconds: Value(row.readNullable<int>('seconds')),
          ),
        );
      }
    }

    // Rebuild plan_exercises without the old sets/reps/weight/seconds columns.
    await m.alterTable(TableMigration(planExercises));
  }
}

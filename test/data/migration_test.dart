import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fithubz/data/database/app_database.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';

/// Creates a database exactly like version 1 of the app left it,
/// with one plan, so we can check that updating keeps the data.
void _createVersion1(dynamic rawDb) {
  rawDb.execute('''
    CREATE TABLE exercises (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      category TEXT NOT NULL,
      tracking_type TEXT NOT NULL,
      primary_muscle TEXT NOT NULL,
      equipment TEXT NOT NULL,
      instructions TEXT NOT NULL DEFAULT '',
      is_custom INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE workout_plans (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      goal TEXT NOT NULL,
      duration_minutes INTEGER NOT NULL,
      description TEXT NOT NULL DEFAULT '',
      weekdays TEXT NOT NULL DEFAULT '',
      created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
    );
    CREATE TABLE plan_exercises (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      plan_id INTEGER NOT NULL REFERENCES workout_plans (id) ON DELETE CASCADE,
      exercise_id INTEGER NOT NULL REFERENCES exercises (id),
      position INTEGER NOT NULL,
      tracking_type TEXT NOT NULL,
      sets INTEGER NULL,
      reps INTEGER NULL,
      weight_kg REAL NULL,
      seconds INTEGER NULL,
      minutes INTEGER NULL,
      distance_km REAL NULL,
      rounds INTEGER NULL,
      work_seconds INTEGER NULL,
      interval_rest_seconds INTEGER NULL,
      rest_seconds INTEGER NOT NULL DEFAULT 90,
      notes TEXT NOT NULL DEFAULT ''
    );

    INSERT INTO exercises (id, name, category, tracking_type, primary_muscle, equipment)
      VALUES (1, 'Bench Press', 'strength', 'reps', 'chest', 'barbell'),
             (2, 'Plank', 'isometric', 'timed', 'core', 'mat'),
             (3, 'Easy Run', 'running', 'cardio', 'cardiovascular', 'none');
    INSERT INTO workout_plans (id, name, goal, duration_minutes, weekdays)
      VALUES (1, 'Old Plan', 'strength', 50, '1,4');
    INSERT INTO plan_exercises
      (plan_id, exercise_id, position, tracking_type, sets, reps, weight_kg, seconds, minutes, distance_km, rest_seconds)
      VALUES (1, 1, 0, 'reps',   3, 10, 40, NULL, NULL, NULL, 120),
             (1, 2, 1, 'timed',  2, NULL, NULL, 45, NULL, NULL, 30),
             (1, 3, 2, 'cardio', NULL, NULL, NULL, NULL, 25, 4.5, 0);

    PRAGMA user_version = 1;
  ''');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('plans from version 1 survive the update to the newest version', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: _createVersion1));
    addTearDown(db.close);

    final plans = await PlanRepository(db).getAll();

    expect(plans, hasLength(1));
    final plan = plans.single;
    expect(plan.name, 'Old Plan');
    expect(plan.weekdays, {1, 4});
    expect(plan.exercises.map((e) => e.target.describe()), [
      '3 × 10 @ 40 kg',
      '2 × 45 s',
      '25 min · 4.5 km',
    ]);
    expect(plan.exercises.first.restSeconds, 120);
    expect(await db.select(db.planExerciseSets).get(), hasLength(5));

    // Version 3: the activities table exists and new exercises were added.
    expect(await db.select(db.activities).get(), isEmpty);
    final exerciseNames = (await db.select(db.exercises).get()).map((e) => e.name);
    expect(exerciseNames, containsAll(['Bench Press', 'Volleyball', 'Deadlift']));
  });
}

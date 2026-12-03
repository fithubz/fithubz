import 'package:drift/drift.dart';

import 'package:fithubz/data/database/app_database.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/validation_exception.dart';

/// Loads and saves exercises.
///
/// The rest of the app only sees [Exercise] objects, never database rows.
/// That way the UI does not depend on how the data is stored.
class ExerciseRepository {
  ExerciseRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$ExercisesTable, ExerciseRow> get _sorted =>
      _db.select(_db.exercises)..orderBy([(t) => OrderingTerm.asc(t.name)]);

  /// All exercises, sorted by name. Emits again whenever the table changes.
  Stream<List<Exercise>> watchAll() =>
      _sorted.watch().map((rows) => rows.map(toDomain).toList());

  Future<List<Exercise>> getAll() async =>
      (await _sorted.get()).map(toDomain).toList();

  Future<Exercise?> getById(int id) async {
    final row = await (_db.select(_db.exercises)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : toDomain(row);
  }

  /// Saves an exercise the user created and returns it with its new id.
  Future<Exercise> addCustom(Exercise exercise) async {
    final name = exercise.name.trim();
    if (name.isEmpty) {
      throw const ValidationException('Please enter a name for the exercise');
    }
    if (name.length > 80) {
      throw const ValidationException('The name can have at most 80 characters');
    }
    final existing = await (_db.select(_db.exercises)
          ..where((t) => t.name.lower().equals(name.toLowerCase())))
        .getSingleOrNull();
    if (existing != null) {
      throw ValidationException('An exercise called "$name" already exists');
    }

    final id = await _db.into(_db.exercises).insert(
          ExercisesCompanion.insert(
            name: name,
            category: exercise.category,
            trackingType: exercise.trackingType,
            primaryMuscle: exercise.primaryMuscle,
            equipment: exercise.equipment,
            instructions: Value(exercise.instructions.trim()),
            isCustom: const Value(true),
          ),
        );
    return (await getById(id))!;
  }

  /// Deletes a custom exercise. Built-in exercises and exercises that are
  /// still used in a plan cannot be deleted.
  Future<void> deleteCustom(Exercise exercise) async {
    final id = exercise.id;
    if (id == null || !exercise.isCustom) {
      throw const ValidationException('Built-in exercises cannot be deleted');
    }
    final usage = await (_db.select(_db.planExercises)
          ..where((t) => t.exerciseId.equals(id))
          ..limit(1))
        .get();
    if (usage.isNotEmpty) {
      throw const ValidationException(
        'This exercise is used in a plan. Remove it from the plan first.',
      );
    }
    await (_db.delete(_db.exercises)..where((t) => t.id.equals(id))).go();
  }

  /// Converts a database row into a domain object.
  static Exercise toDomain(ExerciseRow row) => Exercise(
        id: row.id,
        name: row.name,
        category: row.category,
        trackingType: row.trackingType,
        primaryMuscle: row.primaryMuscle,
        equipment: row.equipment,
        instructions: row.instructions,
        isCustom: row.isCustom,
      );
}

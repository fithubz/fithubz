import 'package:drift/drift.dart';

import 'package:fithubz/data/database/app_database.dart';
import 'package:fithubz/data/repositories/exercise_repository.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise_target.dart';
import 'package:fithubz/domain/models/plan_exercise.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/domain/validation_exception.dart';

/// Create, read, update and delete training plans (CRUD).
///
/// A plan is stored in three tables: `workout_plans` (name, goal, ...),
/// `plan_exercises` (one row per exercise) and `plan_exercise_sets`
/// (one row per set). This class hides that split:
/// it takes and returns complete [WorkoutPlan] objects.
class PlanRepository {
  PlanRepository(this._db);

  final AppDatabase _db;

  /// All plans, sorted by name. Emits again whenever a plan changes.
  Stream<List<WorkoutPlan>> watchAll() async* {
    yield await getAll();
    final changes = _db.tableUpdates(
      TableUpdateQuery.onAllTables([_db.workoutPlans, _db.planExercises]),
    );
    await for (final _ in changes) {
      yield await getAll();
    }
  }

  /// Plans scheduled on a weekday (1 = Monday ... 7 = Sunday).
  Stream<List<WorkoutPlan>> watchForWeekday(int weekday) => watchAll()
      .map((plans) => plans.where((p) => p.isScheduledOn(weekday)).toList());

  Future<List<WorkoutPlan>> getAll() async {
    final planRows = await (_db.select(_db.workoutPlans)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    if (planRows.isEmpty) return [];

    // Load all plan exercises together with their exercise in one query.
    final query = _db.select(_db.planExercises).join([
      innerJoin(
        _db.exercises,
        _db.exercises.id.equalsExp(_db.planExercises.exerciseId),
      ),
    ])
      ..orderBy([OrderingTerm.asc(_db.planExercises.position)]);

    // Load all sets, grouped by their plan exercise.
    final setRows = await (_db.select(_db.planExerciseSets)
          ..orderBy([(t) => OrderingTerm.asc(t.setIndex)]))
        .get();
    final setsByEntry = <int, List<PlanSetRow>>{};
    for (final set in setRows) {
      setsByEntry.putIfAbsent(set.planExerciseId, () => []).add(set);
    }

    final byPlan = <int, List<PlanExercise>>{};
    for (final row in await query.get()) {
      final entry = row.readTable(_db.planExercises);
      final exercise = ExerciseRepository.toDomain(row.readTable(_db.exercises));
      byPlan.putIfAbsent(entry.planId, () => []).add(
            PlanExercise(
              exercise: exercise,
              target: _toTarget(entry, setsByEntry[entry.id] ?? const []),
              restSeconds: entry.restSeconds,
              notes: entry.notes,
            ),
          );
    }

    return [
      for (final row in planRows) _toDomain(row, byPlan[row.id] ?? const []),
    ];
  }

  Future<WorkoutPlan?> getById(int id) async {
    for (final plan in await getAll()) {
      if (plan.id == id) return plan;
    }
    return null;
  }

  /// Saves a new plan (id == null) or updates an existing one.
  /// Returns the saved plan with its id.
  ///
  /// Runs in a transaction: either everything is saved or nothing.
  Future<WorkoutPlan> save(WorkoutPlan plan) {
    return _db.transaction(() async {
      final values = WorkoutPlansCompanion(
        name: Value(plan.name),
        goal: Value(plan.goal),
        durationMinutes: Value(plan.durationMinutes),
        description: Value(plan.description),
        weekdays: Value(_formatWeekdays(plan.weekdays)),
      );

      final int id;
      final existingId = plan.id;
      if (existingId == null) {
        id = await _db.into(_db.workoutPlans).insert(values);
      } else {
        id = existingId;
        final updated = await (_db.update(_db.workoutPlans)
              ..where((t) => t.id.equals(id)))
            .write(values);
        if (updated == 0) {
          throw const ValidationException('This plan does not exist anymore');
        }
        // Simplest way to save a changed exercise list: replace it.
        await (_db.delete(_db.planExercises)..where((t) => t.planId.equals(id)))
            .go();
      }

      for (var i = 0; i < plan.exercises.length; i++) {
        final entry = plan.exercises[i];
        final entryId =
            await _db.into(_db.planExercises).insert(_toCompanion(id, i, entry));
        for (final set in _toSetCompanions(entryId, entry.target)) {
          await _db.into(_db.planExerciseSets).insert(set);
        }
      }

      return plan.toBuilder().setId(id).build();
    });
  }

  /// Deletes a plan. Its plan exercises are deleted by ON DELETE CASCADE.
  Future<void> delete(int id) async {
    await (_db.delete(_db.workoutPlans)..where((t) => t.id.equals(id))).go();
  }

  /// Saves a copy of [plan] under a new name.
  Future<WorkoutPlan> duplicate(WorkoutPlan plan) {
    var name = '${plan.name} (copy)';
    if (name.length > WorkoutPlan.maxNameLength) {
      name = name.substring(0, WorkoutPlan.maxNameLength);
    }
    return save(plan.toBuilder().setId(null).setName(name).build());
  }

  // ------------------------------------------------------------- mapping

  /// Rebuilds a plan from the database. Even loading goes through the
  /// Builder, so a plan from the database is validated like any other.
  WorkoutPlan _toDomain(PlanRow row, List<PlanExercise> entries) {
    final builder = WorkoutPlanBuilder()
        .setId(row.id)
        .setName(row.name)
        .setGoal(row.goal)
        .setDuration(row.durationMinutes)
        .setDescription(row.description)
        .setWeekdays(_parseWeekdays(row.weekdays));
    for (final e in entries) {
      builder.addExercise(
        e.exercise,
        e.target,
        restSeconds: e.restSeconds,
        notes: e.notes,
      );
    }
    return builder.build();
  }

  ExerciseTarget _toTarget(PlanExerciseRow r, List<PlanSetRow> sets) =>
      switch (r.trackingType) {
        TrackingType.reps => RepsTarget([
            for (final s in sets) RepsSet(reps: s.reps ?? 1, weightKg: s.weightKg),
          ]),
        TrackingType.timed => TimedTarget([for (final s in sets) s.seconds ?? 30]),
        TrackingType.cardio =>
          CardioTarget(minutes: r.minutes ?? 1, distanceKm: r.distanceKm),
        TrackingType.intervals => IntervalTarget(
            rounds: r.rounds ?? 1,
            workSeconds: r.workSeconds ?? 20,
            restSeconds: r.intervalRestSeconds ?? 10,
          ),
      };

  PlanExercisesCompanion _toCompanion(int planId, int position, PlanExercise e) {
    final exerciseId = e.exercise.id;
    if (exerciseId == null) {
      throw ValidationException('${e.exercise.name} is not saved in the library');
    }
    final base = PlanExercisesCompanion.insert(
      planId: planId,
      exerciseId: exerciseId,
      position: position,
      trackingType: e.target.trackingType,
      restSeconds: Value(e.restSeconds),
      notes: Value(e.notes),
    );
    // Cardio and intervals are stored in this row, sets in their own table.
    return switch (e.target) {
      CardioTarget(:final minutes, :final distanceKm) =>
        base.copyWith(minutes: Value(minutes), distanceKm: Value(distanceKm)),
      IntervalTarget(:final rounds, :final workSeconds, :final restSeconds) =>
        base.copyWith(
          rounds: Value(rounds),
          workSeconds: Value(workSeconds),
          intervalRestSeconds: Value(restSeconds),
        ),
      RepsTarget() || TimedTarget() => base,
    };
  }

  List<PlanExerciseSetsCompanion> _toSetCompanions(int entryId, ExerciseTarget target) =>
      switch (target) {
        RepsTarget(:final sets) => [
            for (var i = 0; i < sets.length; i++)
              PlanExerciseSetsCompanion.insert(
                planExerciseId: entryId,
                setIndex: i,
                reps: Value(sets[i].reps),
                weightKg: Value(sets[i].weightKg),
              ),
          ],
        TimedTarget(:final secondsPerSet) => [
            for (var i = 0; i < secondsPerSet.length; i++)
              PlanExerciseSetsCompanion.insert(
                planExerciseId: entryId,
                setIndex: i,
                seconds: Value(secondsPerSet[i]),
              ),
          ],
        CardioTarget() || IntervalTarget() => const [],
      };

  static String _formatWeekdays(Set<int> weekdays) =>
      (weekdays.toList()..sort()).join(',');

  static List<int> _parseWeekdays(String text) => text.isEmpty
      ? const []
      : text.split(',').map(int.parse).toList();
}

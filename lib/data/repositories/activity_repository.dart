import 'package:drift/drift.dart';

import 'package:fithubz/data/database/app_database.dart';
import 'package:fithubz/domain/models/activity.dart';
import 'package:fithubz/domain/validation_exception.dart';

/// Create, read, update and delete logged activities.
class ActivityRepository {
  ActivityRepository(this._db);

  final AppDatabase _db;

  /// All activities, newest first. Emits again whenever one changes.
  Stream<List<Activity>> watchAll() => (_db.select(_db.activities)
        ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
      .watch()
      .map((rows) => rows.map(toDomain).toList());

  Future<List<Activity>> getAll() async => (await (_db.select(_db.activities)
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
          .get())
      .map(toDomain)
      .toList();

  /// Saves a new activity (id == null) or updates an existing one.
  Future<Activity> save(Activity activity) async {
    activity.validate();
    final values = ActivitiesCompanion(
      sportKey: Value(activity.sportKey),
      title: Value(activity.title),
      startedAt: Value(activity.startedAt),
      durationMinutes: Value(activity.durationMinutes),
      distanceKm: Value(activity.distanceKm),
      floors: Value(activity.floors),
      calories: Value(activity.calories),
      notes: Value(activity.notes.trim()),
      planId: Value(activity.planId),
    );
    final id = activity.id;
    if (id == null) {
      return activity.withId(await _db.into(_db.activities).insert(values));
    }
    final updated = await (_db.update(_db.activities)..where((t) => t.id.equals(id)))
        .write(values);
    if (updated == 0) {
      throw const ValidationException('This activity does not exist anymore');
    }
    return activity;
  }

  Future<void> delete(int id) async {
    await (_db.delete(_db.activities)..where((t) => t.id.equals(id))).go();
  }

  static Activity toDomain(ActivityRow row) => Activity(
        id: row.id,
        sportKey: row.sportKey,
        title: row.title,
        startedAt: row.startedAt,
        durationMinutes: row.durationMinutes,
        distanceKm: row.distanceKm,
        floors: row.floors,
        calories: row.calories,
        notes: row.notes,
        planId: row.planId,
      );
}

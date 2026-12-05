import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fithubz/data/database/app_database.dart';
import 'package:fithubz/data/repositories/activity_repository.dart';
import 'package:fithubz/data/repositories/exercise_repository.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/domain/models/activity.dart';
import 'package:fithubz/domain/plan_templates.dart';
import 'package:fithubz/domain/validation_exception.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late ActivityRepository activities;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    activities = ActivityRepository(db);
  });
  tearDown(() => db.close());

  test('log, edit and delete an activity', () async {
    final saved = await activities.save(Activity(
      sportKey: 'volleyball',
      startedAt: DateTime(2026, 12, 1, 18),
      durationMinutes: 90,
      notes: 'Rolled my ankle a bit in the 3rd set',
    ));
    expect(saved.id, isNotNull);

    await activities.save(Activity(
      id: saved.id,
      sportKey: 'volleyball',
      startedAt: saved.startedAt,
      durationMinutes: 75,
      notes: saved.notes,
    ));
    final all = await activities.getAll();
    expect(all, hasLength(1));
    expect(all.single.durationMinutes, 75);
    expect(all.single.sport.name, 'Volleyball');
    expect(all.single.notes, contains('ankle'));

    await activities.delete(saved.id!);
    expect(await activities.getAll(), isEmpty);
  });

  test('history is sorted newest first', () async {
    for (final day in [3, 1, 2]) {
      await activities.save(Activity(
        sportKey: 'running',
        startedAt: DateTime(2026, 12, day, 7),
        durationMinutes: 30,
        distanceKm: 5,
      ));
    }
    final days = (await activities.getAll()).map((a) => a.startedAt.day).toList();
    expect(days, [3, 2, 1]);
  });

  test('invalid activities are not saved', () async {
    await expectLater(
      activities.save(Activity(
        sportKey: 'running',
        startedAt: DateTime(2026, 12, 1),
        durationMinutes: 0,
      )),
      throwsA(isA<ValidationException>()),
    );
    expect(await activities.getAll(), isEmpty);
  });

  test('deleting a plan keeps its logged activities', () async {
    final library = await ExerciseRepository(db).getAll();
    final plan = await PlanRepository(db).save(PlanTemplates(library).legDay());
    await activities.save(Activity(
      sportKey: 'strength_training',
      title: plan.name,
      planId: plan.id,
      startedAt: DateTime(2026, 12, 1, 17),
      durationMinutes: 60,
    ));

    await PlanRepository(db).delete(plan.id!);

    final logged = await activities.getAll();
    expect(logged, hasLength(1));
    expect(logged.single.displayName, 'Leg Day');
    expect(logged.single.planId, isNull);
  });
}

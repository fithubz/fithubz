import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fithubz/data/database/app_database.dart';
import 'package:fithubz/data/repositories/exercise_repository.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/data/seed/exercise_seed.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/plan_templates.dart';
import 'package:fithubz/domain/validation_exception.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late ExerciseRepository exercises;
  late PlanRepository plans;

  // Every test gets a fresh database that only lives in memory.
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    exercises = ExerciseRepository(db);
    plans = PlanRepository(db);
  });
  tearDown(() => db.close());

  test('the exercise library is filled on first start', () async {
    final all = await exercises.getAll();
    expect(all, hasLength(exerciseSeed.length));
    expect(all.every((e) => e.id != null), isTrue);
  });

  test('create, read, update and delete a plan', () async {
    final library = await exercises.getAll();
    final template = PlanTemplates(library).pushDay();

    // Create
    final saved = await plans.save(template);
    expect(saved.id, isNotNull);

    // Read
    final loaded = await plans.getById(saved.id!);
    expect(loaded, isNotNull);
    expect(loaded!.name, 'Push Day');
    expect(loaded.exercises.map((e) => e.target.describe()),
        template.exercises.map((e) => e.target.describe()));

    // Update
    final edited = await plans.save(
      loaded.toBuilder().setName('Push Day A').removeExerciseAt(4).scheduleOn(1).build(),
    );
    final reloaded = await plans.getById(saved.id!);
    expect(edited.id, saved.id);
    expect(reloaded!.name, 'Push Day A');
    expect(reloaded.exercises, hasLength(4));
    expect(reloaded.weekdays, {1});

    // Delete (plan exercises are removed by ON DELETE CASCADE)
    await plans.delete(saved.id!);
    expect(await plans.getAll(), isEmpty);
    expect(await db.select(db.planExercises).get(), isEmpty);
  });

  test('all kinds of targets survive saving and loading', () async {
    final library = await exercises.getAll();
    for (final template in PlanTemplates(library).all()) {
      final saved = await plans.save(template);
      final loaded = await plans.getById(saved.id!);
      expect(loaded!.exercises.map((e) => e.target.describe()),
          template.exercises.map((e) => e.target.describe()),
          reason: template.name);
    }
  });

  test('custom exercises: add, reject duplicates, protect used ones', () async {
    final custom = await exercises.addCustom(const Exercise(
      name: 'Sled Push',
      category: ExerciseCategory.strength,
      trackingType: TrackingType.reps,
      primaryMuscle: MuscleGroup.quads,
    ));
    expect(custom.id, isNotNull);
    expect(custom.isCustom, isTrue);

    await expectLater(
      () => exercises.addCustom(const Exercise(
        name: 'sled push',
        category: ExerciseCategory.strength,
        trackingType: TrackingType.reps,
        primaryMuscle: MuscleGroup.quads,
      )),
      throwsA(isA<ValidationException>()),
    );

    final library = await exercises.getAll();
    final bench = library.firstWhere((e) => e.name == 'Bench Press');
    await expectLater(
        () => exercises.deleteCustom(bench), throwsA(isA<ValidationException>()));

    await exercises.deleteCustom(custom);
    expect(await exercises.getById(custom.id!), isNull);
  });
}

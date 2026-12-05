import 'package:flutter_test/flutter_test.dart';

import 'package:fithubz/data/seed/exercise_seed.dart';
import 'package:fithubz/domain/models/activity.dart';
import 'package:fithubz/domain/sports.dart';
import 'package:fithubz/domain/validation_exception.dart';

void main() {
  test('sport keys and names are unique', () {
    final keys = Sports.all.map((s) => s.key).toList();
    final names = Sports.all.map((s) => s.name.toLowerCase()).toList();
    expect(keys.toSet().length, keys.length);
    expect(names.toSet().length, names.length);
    expect(Sports.all.length, greaterThanOrEqualTo(100));
  });

  test('unknown keys fall back to "Other"', () {
    expect(Sports.byKey('volleyball').name, 'Volleyball');
    expect(Sports.byKey('does_not_exist'), Sports.other);
  });

  test('sports are in the exercise library too', () {
    final names = exerciseSeed.map((e) => e.name).toSet();
    expect(names, containsAll(['Volleyball', 'Tennis', 'Hiking', 'Boxing', 'Skiing']));
    // Workout types are not exercises.
    expect(names, isNot(contains('Strength training')));
  });

  group('Activity', () {
    Activity run({int minutes = 30, double? km = 5, DateTime? at}) => Activity(
          sportKey: 'running',
          startedAt: at ?? DateTime(2026, 12, 1, 18),
          durationMinutes: minutes,
          distanceKm: km,
        );

    test('calculates the pace', () {
      expect(run().paceMinutesPerKm, 6);
      expect(run(km: null).paceMinutesPerKm, isNull);
    });

    test('rejects invalid values', () {
      expect(() => run(minutes: 0).validate(), throwsA(isA<ValidationException>()));
      expect(() => run(km: -1).validate(), throwsA(isA<ValidationException>()));
      expect(
        () => run(at: DateTime.now().add(const Duration(days: 1))).validate(),
        throwsA(isA<ValidationException>()),
      );
      run().validate(); // valid, does not throw
    });
  });
}

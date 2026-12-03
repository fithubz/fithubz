import 'package:flutter_test/flutter_test.dart';

import 'package:fithubz/data/seed/exercise_seed.dart';
import 'package:fithubz/domain/plan_templates.dart';

void main() {
  // The seed exercises with fake ids, like they would come from the database.
  final library = [
    for (var i = 0; i < exerciseSeed.length; i++) exerciseSeed[i].copyWith(id: i + 1),
  ];

  test('exercise names in the library are unique', () {
    final names = exerciseSeed.map((e) => e.name.toLowerCase()).toList();
    expect(names.toSet().length, names.length);
  });

  test('every template builds a valid plan', () {
    final templates = PlanTemplates(library).all();

    expect(templates, hasLength(10));
    for (final plan in templates) {
      expect(plan.exercises.length, greaterThanOrEqualTo(3), reason: plan.name);
      expect(plan.id, isNull, reason: 'templates are not saved yet');
    }
  });

  test('template names are unique', () {
    final names = PlanTemplates(library).all().map((p) => p.name).toList();
    expect(names.toSet().length, names.length);
  });
}

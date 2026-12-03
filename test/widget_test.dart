import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fithubz/app.dart';
import 'package:fithubz/data/database/app_database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('App starts and shows the navigation', (tester) async {
    await tester.pumpWidget(FitHubzApp(database: AppDatabase(NativeDatabase.memory())));
    await tester.pump();

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Workouts'), findsWidgets);
    expect(find.text('Progress'), findsWidgets);
    expect(find.text('Profile'), findsWidgets);

    // Close the app so the database and its timers are cleaned up.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}

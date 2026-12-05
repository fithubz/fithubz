import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_theme.dart';
import 'package:fithubz/data/database/app_database.dart';
import 'package:fithubz/data/repositories/activity_repository.dart';
import 'package:fithubz/data/repositories/exercise_repository.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/ui/shell/app_shell.dart';

/// Root widget: creates the database and repositories, sets up the theme
/// and shows the main navigation.
///
/// The repositories are handed down with `provider`, so any screen can get
/// them with `context.read<PlanRepository>()`. This keeps the layers apart:
/// screens never talk to the database directly.
class FitHubzApp extends StatelessWidget {
  const FitHubzApp({super.key, this.database});

  /// Tests pass an in-memory database here. The app uses the real file.
  final AppDatabase? database;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>(
          create: (_) => database ?? AppDatabase(),
          dispose: (_, db) => db.close(),
        ),
        ProxyProvider<AppDatabase, ExerciseRepository>(
          update: (_, db, _) => ExerciseRepository(db),
        ),
        ProxyProvider<AppDatabase, PlanRepository>(
          update: (_, db, _) => PlanRepository(db),
        ),
        ProxyProvider<AppDatabase, ActivityRepository>(
          update: (_, db, _) => ActivityRepository(db),
        ),
      ],
      child: MaterialApp(
        title: 'FitHubz',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const AppShell(),
      ),
    );
  }
}

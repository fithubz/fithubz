import 'package:flutter/material.dart';

import 'package:fithubz/core/theme/app_theme.dart';
import 'package:fithubz/ui/shell/app_shell.dart';

/// Root widget: sets up the theme and the main navigation shell.
class FitHubzApp extends StatelessWidget {
  const FitHubzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitHubz',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const AppShell(),
    );
  }
}

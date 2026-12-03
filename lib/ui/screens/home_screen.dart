import 'package:flutter/material.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/ui/widgets/empty_state.dart';
import 'package:fithubz/ui/widgets/fithubz_logo.dart';

/// The start screen: greeting, slogan and today's workouts.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: FitHubzLogo(),
          ),
          const SizedBox(height: 28),
          Text(
            _greeting(),
            style: textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
          ),
          Text(
            'Ready to train?',
            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'The only place you actually push, pull, and commit.',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 28),
          Text(
            "Today's workouts",
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const EmptyState(
            icon: Icons.event_available,
            title: 'Nothing planned today',
            message: 'Create a plan in the Workouts tab to see it here.',
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:fithubz/ui/widgets/empty_state.dart';

/// Lists all training plans. Placeholder until the database exists.
class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workouts')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          EmptyState(
            icon: Icons.fitness_center,
            title: 'No plans yet',
            message: 'Your training plans will appear here.',
          ),
        ],
      ),
    );
  }
}

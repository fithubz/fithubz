import 'package:flutter/material.dart';

import 'package:fithubz/ui/widgets/empty_state.dart';

/// Statistics, charts and personal records. Placeholder for now.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          EmptyState(
            icon: Icons.insights,
            title: 'No data yet',
            message: 'Finish your first workout to see your progress.',
          ),
        ],
      ),
    );
  }
}

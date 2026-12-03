import 'package:flutter/material.dart';

import 'package:fithubz/ui/widgets/empty_state.dart';

/// Profile, body measurements and settings. Placeholder for now.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          EmptyState(
            icon: Icons.person_outline,
            title: 'Your profile',
            message: 'Settings, body measurements and backups will live here.',
          ),
        ],
      ),
    );
  }
}

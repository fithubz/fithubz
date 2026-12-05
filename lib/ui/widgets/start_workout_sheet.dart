import 'package:flutter/material.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/ui/screens/log_activity_screen.dart';

/// Bottom sheet that opens when the "+" button is tapped.
///
/// The actions are placeholders for now and will be connected
/// to real features later (workout mode, GPS run, ...).
class StartWorkoutSheet extends StatelessWidget {
  const StartWorkoutSheet({super.key});

  void _comingSoon(BuildContext context, String feature) {
    // Get the messenger before closing the sheet, because the
    // sheet's context is gone after pop().
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text('$feature is coming soon')));
  }

  void _logActivity(BuildContext context) {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    navigator.pop();
    navigator
        .push<Object?>(MaterialPageRoute(builder: (_) => const LogActivityScreen()))
        .then((saved) {
      if (saved != null) messenger.showSnackBar(const SnackBar(content: Text('Activity logged')));
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetOption(
              icon: Icons.add_task,
              title: 'Log an activity',
              subtitle: 'Training, a game, a run, any of 100+ sports',
              onTap: () => _logActivity(context),
            ),
            _SheetOption(
              icon: Icons.play_arrow_rounded,
              title: 'Start from a plan',
              subtitle: 'Pick one of your training plans',
              onTap: () => _comingSoon(context, 'Starting a plan'),
            ),
            _SheetOption(
              icon: Icons.flash_on,
              title: 'Quick workout',
              subtitle: 'Log exercises as you go',
              onTap: () => _comingSoon(context, 'Quick workout'),
            ),
            _SheetOption(
              icon: Icons.directions_run,
              title: 'Run',
              subtitle: 'Track a run with GPS',
              onTap: () => _comingSoon(context, 'GPS running'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.accentBright),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textSecondary)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
    );
  }
}

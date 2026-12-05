import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/core/utils/dates.dart';
import 'package:fithubz/core/utils/weekdays.dart';
import 'package:fithubz/data/repositories/activity_repository.dart';
import 'package:fithubz/domain/models/activity.dart';
import 'package:fithubz/domain/models/exercise_target.dart';
import 'package:fithubz/ui/screens/activity_form_screen.dart';
import 'package:fithubz/ui/screens/log_activity_screen.dart';
import 'package:fithubz/ui/widgets/empty_state.dart';
import 'package:fithubz/ui/widgets/feedback.dart';
import 'package:fithubz/ui/widgets/sport_icon.dart';

/// This week's summary and the history of all logged activities.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late final Stream<List<Activity>> _activities;

  @override
  void initState() {
    super.initState();
    _activities = context.read<ActivityRepository>().watchAll();
  }

  Future<void> _log() async {
    final saved = await Navigator.push<Activity>(
      context,
      MaterialPageRoute(builder: (_) => const LogActivityScreen()),
    );
    if (saved != null && mounted) showMessage(context, '"${saved.displayName}" logged');
  }

  void _edit(Activity activity) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ActivityFormScreen(activity: activity)),
    );
  }

  Future<void> _delete(Activity activity) async {
    final repository = context.read<ActivityRepository>();
    await repository.delete(activity.id!);
    if (!mounted) return;
    showMessage(
      context,
      '"${activity.displayName}" deleted',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => repository.save(
          Activity(
            sportKey: activity.sportKey,
            title: activity.title,
            startedAt: activity.startedAt,
            durationMinutes: activity.durationMinutes,
            distanceKm: activity.distanceKm,
            floors: activity.floors,
            calories: activity.calories,
            notes: activity.notes,
            planId: activity.planId,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'log-activity',
        onPressed: _log,
        icon: const Icon(Icons.add),
        label: const Text('Log activity', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<List<Activity>>(
        stream: _activities,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Could not load activities: ${snapshot.error}'));
          }
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final activities = snapshot.data!;

          // Group the history by day (newest first, already sorted).
          final byDay = <DateTime, List<Activity>>{};
          for (final a in activities) {
            byDay.putIfAbsent(dateOnly(a.startedAt), () => []).add(a);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            children: [
              _WeekSummary(activities: activities),
              const SizedBox(height: 24),
              Text('History', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              if (activities.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: EmptyState(
                    icon: Icons.history,
                    title: 'Nothing logged yet',
                    message: 'Tap "Log activity" after training, a game or a run.',
                  ),
                )
              else
                for (final entry in byDay.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                    child: Text(
                      formatDay(entry.key).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  for (final activity in entry.value)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Dismissible(
                        key: ValueKey('activity-${activity.id}'),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _delete(activity),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(Icons.delete_outline, color: AppColors.error),
                        ),
                        child: _ActivityTile(activity: activity, onTap: () => _edit(activity)),
                      ),
                    ),
                ],
            ],
          );
        },
      ),
    );
  }
}

/// Totals for this week plus minutes per day as small bars.
class _WeekSummary extends StatelessWidget {
  const _WeekSummary({required this.activities});

  final List<Activity> activities;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekStart = startOfWeek(now);
    final thisWeek = activities.where((a) => !a.startedAt.isBefore(weekStart)).toList();

    final minutesPerDay = List<int>.filled(7, 0);
    var totalMinutes = 0;
    var totalKm = 0.0;
    for (final a in thisWeek) {
      minutesPerDay[a.startedAt.weekday - 1] += a.durationMinutes;
      totalMinutes += a.durationMinutes;
      totalKm += a.distanceKm ?? 0;
    }
    final maxMinutes = minutesPerDay.reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This week', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            Row(
              children: [
                _Stat(value: '${thisWeek.length}', label: 'Activities'),
                _Stat(value: formatDuration(totalMinutes), label: 'Time'),
                _Stat(
                  value: totalKm == 0 ? '–' : '${formatNumber(double.parse(totalKm.toStringAsFixed(1)))} km',
                  label: 'Distance',
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 90,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var day = 1; day <= 7; day++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 14,
                            height: maxMinutes == 0
                                ? 4
                                : 4 + 56 * minutesPerDay[day - 1] / maxMinutes,
                            decoration: BoxDecoration(
                              color: day == now.weekday
                                  ? AppColors.accentBright
                                  : minutesPerDay[day - 1] > 0
                                      ? AppColors.accent
                                      : AppColors.surfaceHighest,
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            weekdayLetter(day),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: day == now.weekday
                                  ? AppColors.accentBright
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity, required this.onTap});

  final Activity activity;
  final VoidCallback onTap;

  String _details() {
    final parts = <String>[formatDuration(activity.durationMinutes)];
    final km = activity.distanceKm;
    if (km != null) parts.add('${formatNumber(km)} km');
    if (activity.floors != null) parts.add('${activity.floors} floors');
    if (activity.calories != null) parts.add('${activity.calories} kcal');
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(sportIcon(activity.sport), color: AppColors.accentBright),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            activity.displayName,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          formatTime(activity.startedAt),
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(_details(), style: const TextStyle(color: AppColors.textSecondary)),
                    if (activity.notes.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        activity.notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

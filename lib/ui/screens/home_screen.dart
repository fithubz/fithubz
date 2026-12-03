import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/core/utils/weekdays.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/ui/screens/plan_detail_screen.dart';
import 'package:fithubz/ui/widgets/empty_state.dart';
import 'package:fithubz/ui/widgets/fithubz_logo.dart';
import 'package:fithubz/ui/widgets/plan_card.dart';

/// The start screen: greeting, this week and today's workouts.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Stream<List<WorkoutPlan>> _plans;

  @override
  void initState() {
    super.initState();
    _plans = context.read<PlanRepository>().watchAll();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = DateTime.now().weekday;

    return SafeArea(
      child: StreamBuilder<List<WorkoutPlan>>(
        stream: _plans,
        builder: (context, snapshot) {
          final plans = snapshot.data ?? const <WorkoutPlan>[];
          final todays = plans.where((p) => p.isScheduledOn(today)).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              const Align(alignment: Alignment.centerLeft, child: FitHubzLogo()),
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
              const SizedBox(height: 24),
              _WeekStrip(plans: plans, today: today),
              const SizedBox(height: 28),
              Text(
                "Today's workouts",
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              if (!snapshot.hasData)
                const Center(child: CircularProgressIndicator())
              else if (plans.isEmpty)
                const EmptyState(
                  icon: Icons.event_available,
                  title: 'No plans yet',
                  message: 'Create your first plan or add a template in the Workouts tab.',
                )
              else if (todays.isEmpty)
                const EmptyState(
                  icon: Icons.self_improvement,
                  title: 'Rest day',
                  message: 'Nothing scheduled for today. Recover well, or start a quick workout with +.',
                )
              else
                for (final plan in todays)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PlanCard(
                      plan: plan,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PlanDetailScreen(planId: plan.id!)),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// Monday to Sunday, today highlighted, a dot on days with a plan.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.plans, required this.today});

  final List<WorkoutPlan> plans;
  final int today;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Row(
          children: [
            for (var day = 1; day <= 7; day++)
              Expanded(child: _day(day, plans.where((p) => p.isScheduledOn(day)).length)),
          ],
        ),
      ),
    );
  }

  Widget _day(int day, int count) {
    final isToday = day == today;
    return Column(
      children: [
        Text(
          weekdayLetter(day),
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isToday ? AppColors.accentGradient : null,
            color: isToday ? null : AppColors.surfaceHigh,
          ),
          child: Text(
            count == 0 ? '–' : '$count',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: isToday || count > 0 ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

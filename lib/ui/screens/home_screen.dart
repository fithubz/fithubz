import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/core/utils/weekdays.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/ui/screens/exercise_library_screen.dart';
import 'package:fithubz/ui/screens/log_activity_screen.dart';
import 'package:fithubz/ui/screens/plan_detail_screen.dart';
import 'package:fithubz/ui/screens/plan_editor_screen.dart';
import 'package:fithubz/ui/widgets/empty_state.dart';
import 'package:fithubz/ui/widgets/feedback.dart';
import 'package:fithubz/ui/widgets/fithubz_logo.dart';
import 'package:fithubz/ui/widgets/plan_card.dart';
import 'package:fithubz/ui/widgets/start_workout_sheet.dart';

/// The start screen: hero, quick actions, this week and today's plans.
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

  void _push(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday;

    return SafeArea(
      child: StreamBuilder<List<WorkoutPlan>>(
        stream: _plans,
        builder: (context, snapshot) {
          final plans = snapshot.data ?? const <WorkoutPlan>[];
          final todays = plans.where((p) => p.isScheduledOn(today)).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              const Row(
                children: [
                  FitHubzLogo(),
                  Spacer(),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.surfaceHigh,
                    child: Icon(Icons.person, color: AppColors.textSecondary, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _Hero(
                buttonLabel: todays.isNotEmpty
                    ? "Start today's plan"
                    : plans.isEmpty
                        ? 'Create your first plan'
                        : 'Quick workout',
                onPressed: () {
                  if (todays.isNotEmpty) {
                    _push(PlanDetailScreen(planId: todays.first.id!));
                  } else if (plans.isEmpty) {
                    _push(const PlanEditorScreen());
                  } else {
                    showModalBottomSheet<void>(
                      context: context,
                      showDragHandle: true,
                      builder: (_) => const StartWorkoutSheet(),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
              _QuickActions(
                onNewPlan: () => _push(const PlanEditorScreen()),
                onLibrary: () => _push(const ExerciseLibraryScreen()),
                onLog: () => _push(const LogActivityScreen()),
                onNutrition: () => showMessage(context, 'Nutrition is coming soon'),
              ),
              const SizedBox(height: 24),
              _WeekStrip(plans: plans, today: today),
              const SizedBox(height: 24),
              Text("Today's plan", style: Theme.of(context).textTheme.titleLarge),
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
                  message: 'Nothing scheduled for today. Recover well, or start a quick workout.',
                )
              else
                for (final plan in todays)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PlanCard(
                      plan: plan,
                      onTap: () => _push(PlanDetailScreen(planId: plan.id!)),
                    ),
                  ),
              const SizedBox(height: 14),
              const _MotivationBanner(),
            ],
          );
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.buttonLabel, required this.onPressed});

  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const big = TextStyle(fontSize: 34, height: 1.05, fontWeight: FontWeight.w800, letterSpacing: -1);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.divider),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -6,
            child: Icon(
              Icons.fitness_center,
              size: 120,
              color: AppColors.accentBright.withValues(alpha: 0.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR TRAINING. YOUR RULES.',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              const Text('Push.', style: big),
              const Text('Pull.', style: big),
              Text('Commit.', style: big.copyWith(color: AppColors.accentBright)),
              const SizedBox(height: 10),
              const Text(
                'The only place you actually push, pull, and commit.',
                style: TextStyle(color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: onPressed,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(buttonLabel),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onNewPlan,
    required this.onLibrary,
    required this.onLog,
    required this.onNutrition,
  });

  final VoidCallback onNewPlan;
  final VoidCallback onLibrary;
  final VoidCallback onLog;
  final VoidCallback onNutrition;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          children: [
            _QuickAction(icon: Icons.add_box_outlined, label: 'New plan', onTap: onNewPlan),
            _QuickAction(icon: Icons.menu_book_outlined, label: 'Exercises', onTap: onLibrary),
            _QuickAction(icon: Icons.add_task, label: 'Log activity', onTap: onLog),
            _QuickAction(icon: Icons.restaurant_outlined, label: 'Nutrition', onTap: onNutrition),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.7)),
                  color: AppColors.accent.withValues(alpha: 0.12),
                ),
                child: Icon(icon, color: AppColors.accentBright),
              ),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Monday to Sunday, today highlighted, number of plans per day.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.plans, required this.today});

  final List<WorkoutPlan> plans;
  final int today;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('This week', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var day = 1; day <= 7; day++)
              Expanded(child: _day(day, plans.where((p) => p.isScheduledOn(day)).length)),
          ],
        ),
      ],
    );
  }

  Widget _day(int day, int count) {
    final isToday = day == today;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: isToday ? AppColors.accent : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isToday ? AppColors.accent : AppColors.divider),
      ),
      child: Column(
        children: [
          Text(
            weekdayLetter(day),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isToday ? AppColors.onAccent : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: count == 0
                  ? Colors.transparent
                  : isToday
                      ? AppColors.onAccent
                      : AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _MotivationBanner extends StatelessWidget {
  const _MotivationBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [AppColors.surface, AppColors.accent.withValues(alpha: 0.35)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        border: Border.all(color: AppColors.divider),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Small steps.\nBig changes.',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.2),
                ),
                SizedBox(height: 6),
                Text('Stay consistent, stay fit.', style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          ),
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.accent,
            child: Icon(Icons.directions_run, color: AppColors.onAccent, size: 28),
          ),
        ],
      ),
    );
  }
}

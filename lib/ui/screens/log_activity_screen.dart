import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/data/repositories/activity_repository.dart';
import 'package:fithubz/data/repositories/plan_repository.dart';
import 'package:fithubz/domain/models/activity.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/domain/sports.dart';
import 'package:fithubz/ui/screens/activity_form_screen.dart';
import 'package:fithubz/ui/widgets/sport_icon.dart';

/// "What did you do?": pick a sport (or one of your plans) to log.
///
/// Shows recently used sports, a search, group filters and the full
/// alphabetical list.
class LogActivityScreen extends StatefulWidget {
  const LogActivityScreen({super.key});

  @override
  State<LogActivityScreen> createState() => _LogActivityScreenState();
}

class _LogActivityScreenState extends State<LogActivityScreen> {
  late final Future<List<Activity>> _history;
  late final Future<List<WorkoutPlan>> _plans;
  String _query = '';
  SportGroup? _group;

  @override
  void initState() {
    super.initState();
    _history = context.read<ActivityRepository>().getAll();
    _plans = context.read<PlanRepository>().getAll();
  }

  List<Sport> _filtered() {
    final list = Sports.all.where((s) {
      if (s.key == Sports.other.key) return false; // shown at the end
      if (_group != null && s.group != _group) return false;
      return _query.isEmpty || s.name.toLowerCase().contains(_query);
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  Future<void> _open({Sport? sport, WorkoutPlan? plan}) async {
    final saved = await Navigator.push<Activity>(
      context,
      MaterialPageRoute(
        builder: (_) => ActivityFormScreen(sport: sport, plan: plan),
      ),
    );
    if (saved != null && mounted) Navigator.pop(context, saved);
  }

  Future<void> _pickPlan(List<WorkoutPlan> plans) async {
    final plan = await showModalBottomSheet<WorkoutPlan>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Which plan did you do?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            for (final p in plans)
              ListTile(
                leading: const Icon(Icons.fitness_center, color: AppColors.accentBright),
                title: Text(p.name),
                subtitle: Text('${p.durationMinutes} min · ${p.exercises.length} exercises',
                    style: const TextStyle(color: AppColors.textSecondary)),
                onTap: () => Navigator.pop(sheetContext, p),
              ),
          ],
        ),
      ),
    );
    if (plan != null) await _open(plan: plan);
  }

  @override
  Widget build(BuildContext context) {
    final sports = _filtered();
    final searching = _query.isNotEmpty || _group != null;

    return Scaffold(
      appBar: AppBar(),
      body: FutureBuilder<List<Activity>>(
        future: _history,
        builder: (context, historySnapshot) {
          // Up to three different sports used most recently.
          final recent = <Sport>[];
          for (final a in historySnapshot.data ?? const <Activity>[]) {
            if (a.planId == null && !recent.any((s) => s.key == a.sportKey)) {
              recent.add(a.sport);
            }
            if (recent.length == 3) break;
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              const Text(
                'WHAT DID YOU DO?',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),
              if (!searching)
                FutureBuilder<List<WorkoutPlan>>(
                  future: _plans,
                  builder: (context, planSnapshot) {
                    final plans = planSnapshot.data ?? const <WorkoutPlan>[];
                    if (plans.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _BigTile(
                        icon: Icons.fitness_center,
                        title: 'One of my plans',
                        subtitle: 'Mark a plan as done',
                        onTap: () => _pickPlan(plans),
                      ),
                    );
                  },
                ),
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Search sports',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _GroupChip(
                      label: 'All',
                      selected: _group == null,
                      onTap: () => setState(() => _group = null),
                    ),
                    for (final g in SportGroup.values)
                      if (g != SportGroup.other)
                        _GroupChip(
                          label: g.label,
                          selected: _group == g,
                          onTap: () => setState(() => _group = _group == g ? null : g),
                        ),
                  ],
                ),
              ),
              if (!searching && recent.isNotEmpty) ...[
                const _Heading('RECENT'),
                Row(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
                          child: i < recent.length
                              ? _RecentTile(sport: recent[i], onTap: () => _open(sport: recent[i]))
                              : const SizedBox.shrink(),
                        ),
                      ),
                  ],
                ),
              ],
              ..._alphabetical(sports),
              if (!searching || _query.isNotEmpty) ...[
                const _Heading('EVERYTHING ELSE'),
                _SportGroupCard(sports: const [Sports.other], onTap: (s) => _open(sport: s)),
              ],
            ],
          );
        },
      ),
    );
  }

  /// A heading per first letter, with the sports of that letter in one card.
  List<Widget> _alphabetical(List<Sport> sports) {
    final byLetter = <String, List<Sport>>{};
    for (final s in sports) {
      byLetter.putIfAbsent(s.name[0].toUpperCase(), () => []).add(s);
    }
    return [
      for (final entry in byLetter.entries) ...[
        _Heading(entry.key),
        _SportGroupCard(sports: entry.value, onTap: (s) => _open(sport: s)),
      ],
    ];
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _SportGroupCard extends StatelessWidget {
  const _SportGroupCard({required this.sports, required this.onTap});

  final List<Sport> sports;
  final ValueChanged<Sport> onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < sports.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              onTap: () => onTap(sports[i]),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: Icon(sportIcon(sports[i]), color: AppColors.accentBright, size: 28),
              title: Text(sports[i].name,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              subtitle: Text(sports[i].metric.label,
                  style: const TextStyle(color: AppColors.textSecondary)),
              trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _BigTile extends StatelessWidget {
  const _BigTile({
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(icon, color: AppColors.accentBright, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    Text(subtitle, style: const TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.sport, required this.onTap});

  final Sport sport;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 104,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(sportIcon(sport), color: AppColors.accentBright, size: 30),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  sport.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupChip extends StatelessWidget {
  const _GroupChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: selected ? AppColors.onAccent : AppColors.textPrimary,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}

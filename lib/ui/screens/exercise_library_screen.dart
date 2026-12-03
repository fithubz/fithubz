import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/data/repositories/exercise_repository.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/ui/widgets/custom_exercise_sheet.dart';
import 'package:fithubz/ui/widgets/empty_state.dart';
import 'package:fithubz/ui/widgets/exercise_info_sheet.dart';
import 'package:fithubz/ui/widgets/feedback.dart';
import 'package:fithubz/ui/widgets/icon_badge.dart';

/// Browse, search and filter all exercises.
///
/// With [pickMode] the screen is used to choose an exercise for a plan:
/// tapping an exercise closes the screen and returns it.
class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key, this.pickMode = false});

  final bool pickMode;

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  late final Stream<List<Exercise>> _exercises;
  String _query = '';
  ExerciseCategory? _category;
  MuscleGroup? _muscle;

  @override
  void initState() {
    super.initState();
    _exercises = context.read<ExerciseRepository>().watchAll();
  }

  List<Exercise> _filter(List<Exercise> all) => all.where((e) {
        if (_category != null && e.category != _category) return false;
        if (_muscle != null && e.primaryMuscle != _muscle) return false;
        if (_query.isEmpty) return true;
        return e.name.toLowerCase().contains(_query) ||
            e.primaryMuscle.label.toLowerCase().contains(_query) ||
            e.equipment.label.toLowerCase().contains(_query);
      }).toList();

  Future<void> _createCustom() async {
    final created = await showCustomExerciseSheet(context);
    if (created == null || !mounted) return;
    if (widget.pickMode) {
      Navigator.pop(context, created);
    } else {
      showMessage(context, '"${created.name}" added to your library');
    }
  }

  void _onTap(Exercise exercise) {
    if (widget.pickMode) {
      Navigator.pop(context, exercise);
    } else {
      showExerciseInfo(context, exercise);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pickMode ? 'Choose exercise' : 'Exercise library'),
        actions: [
          PopupMenuButton<MuscleGroup>(
            tooltip: 'Filter by muscle group',
            icon: Icon(
              Icons.filter_list,
              color: _muscle == null ? null : AppColors.accent,
            ),
            onSelected: (muscle) => setState(() => _muscle = muscle),
            itemBuilder: (_) => [
              for (final m in MuscleGroup.values)
                PopupMenuItem(value: m, child: Text(m.label)),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createCustom,
        tooltip: 'Create exercise',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search exercises, muscles, equipment',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _CategoryChip(
                  label: 'All',
                  selected: _category == null,
                  onSelected: () => setState(() => _category = null),
                ),
                for (final c in ExerciseCategory.values)
                  _CategoryChip(
                    label: c.label,
                    selected: _category == c,
                    onSelected: () => setState(() => _category = c),
                  ),
              ],
            ),
          ),
          if (_muscle != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: InputChip(
                  label: Text(_muscle!.label),
                  onDeleted: () => setState(() => _muscle = null),
                ),
              ),
            ),
          Expanded(
            child: StreamBuilder<List<Exercise>>(
              stream: _exercises,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Could not load exercises: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final exercises = _filter(snapshot.data!);
                if (exercises.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: EmptyState(
                      icon: Icons.search_off,
                      title: 'No exercises found',
                      message: 'Try another search or create your own exercise with +.',
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                  itemCount: exercises.length,
                  itemBuilder: (context, index) {
                    final e = exercises[index];
                    return ListTile(
                      onTap: () => _onTap(e),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      leading: IconBadge(categoryIcon(e.category), size: 18),
                      title: Text(e.name),
                      subtitle: Text(
                        '${e.category.label} · ${e.primaryMuscle.label}',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      trailing: widget.pickMode
                          ? const Icon(Icons.add_circle_outline, color: AppColors.accent)
                          : e.isCustom
                              ? const Text('Custom',
                                  style: TextStyle(color: AppColors.accent, fontSize: 12))
                              : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

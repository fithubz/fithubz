import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/data/repositories/exercise_repository.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/ui/widgets/custom_exercise_sheet.dart';
import 'package:fithubz/ui/widgets/empty_state.dart';
import 'package:fithubz/ui/widgets/exercise_info_sheet.dart';
import 'package:fithubz/ui/widgets/exercise_thumb.dart';
import 'package:fithubz/ui/widgets/feedback.dart';

/// Browse, search and filter all exercises.
///
/// With [pickMode] the screen is used to choose exercises for a plan:
/// tapping selects exercises, and the button at the bottom returns them
/// as a `List<Exercise>`.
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

  /// Exercises selected in pick mode, in the order they were tapped.
  final List<Exercise> _selected = [];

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
      setState(() => _selected.add(created));
    } else {
      showMessage(context, '"${created.name}" added to your library');
    }
  }

  void _onTap(Exercise exercise) {
    if (widget.pickMode) {
      setState(() {
        if (!_selected.remove(exercise)) _selected.add(exercise);
      });
    } else {
      showExerciseInfo(context, exercise);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pickMode ? 'Add exercises' : 'Exercise library'),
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
      floatingActionButton: widget.pickMode
          ? null
          : FloatingActionButton(
              onPressed: _createCustom,
              tooltip: 'Create exercise',
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: widget.pickMode
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    IconButton.outlined(
                      tooltip: 'Create exercise',
                      onPressed: _createCustom,
                      icon: const Icon(Icons.add),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _selected.isEmpty
                            ? null
                            : () => Navigator.pop(context, List<Exercise>.of(_selected)),
                        child: Text(
                          _selected.isEmpty
                              ? 'Select exercises'
                              : 'Add ${_selected.length} '
                                  '${_selected.length == 1 ? 'exercise' : 'exercises'}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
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
                    final selected = _selected.contains(e);
                    return ListTile(
                      onTap: () => _onTap(e),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      leading: ExerciseThumb(category: e.category, size: 48),
                      title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${e.category.label} · ${e.primaryMuscle.label}',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      trailing: widget.pickMode
                          ? Icon(
                              selected ? Icons.check_circle : Icons.add_circle_outline,
                              color: selected ? AppColors.accent : AppColors.textSecondary,
                            )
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

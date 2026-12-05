import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/core/utils/dates.dart';
import 'package:fithubz/data/repositories/activity_repository.dart';
import 'package:fithubz/domain/models/activity.dart';
import 'package:fithubz/domain/models/exercise_target.dart';
import 'package:fithubz/domain/models/workout_plan.dart';
import 'package:fithubz/domain/sports.dart';
import 'package:fithubz/domain/validation_exception.dart';
import 'package:fithubz/ui/widgets/feedback.dart';
import 'package:fithubz/ui/widgets/sport_icon.dart';
import 'package:fithubz/ui/widgets/value_stepper.dart';

/// Log a new activity or edit a logged one.
///
/// The fields depend on the sport: every sport has a duration, some also a
/// distance (running, swimming) or floors (stair climber).
class ActivityFormScreen extends StatefulWidget {
  const ActivityFormScreen({super.key, this.sport, this.plan, this.activity});

  /// The sport for a new activity.
  final Sport? sport;

  /// The plan that was completed, for a new activity.
  final WorkoutPlan? plan;

  /// An existing activity to edit.
  final Activity? activity;

  @override
  State<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends State<ActivityFormScreen> {
  late final Sport _sport;
  late final TextEditingController _notes;
  late DateTime _startedAt;
  late int _minutes;
  double? _distanceKm;
  int? _floors;
  int? _calories;
  bool _saving = false;

  bool get _isEdit => widget.activity != null;

  @override
  void initState() {
    super.initState();
    final a = widget.activity;
    _sport = a?.sport ??
        widget.sport ??
        (widget.plan != null ? Sports.strengthTraining : Sports.other);
    _notes = TextEditingController(text: a?.notes ?? '');
    _startedAt = a?.startedAt ?? DateTime.now();
    _minutes = a?.durationMinutes ?? widget.plan?.durationMinutes ?? 30;
    _distanceKm = a?.distanceKm;
    _floors = a?.floors;
    _calories = a?.calories;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  String get _title => widget.activity?.displayName ?? widget.plan?.name ?? _sport.name;

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _startedAt,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startedAt),
    );
    if (time == null) return;
    setState(() {
      _startedAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    final repository = context.read<ActivityRepository>();
    final activity = Activity(
      id: widget.activity?.id,
      sportKey: _sport.key,
      title: widget.activity?.title ?? widget.plan?.name,
      startedAt: _startedAt,
      durationMinutes: _minutes,
      distanceKm: _sport.metric.hasDistance ? _distanceKm : null,
      floors: _sport.metric.hasFloors ? _floors : null,
      calories: _calories,
      notes: _notes.text,
      planId: widget.activity?.planId ?? widget.plan?.id,
    );
    setState(() => _saving = true);
    try {
      final saved = await repository.save(activity);
      if (mounted) Navigator.pop(context, saved);
    } on ValidationException catch (e) {
      if (mounted) showMessage(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final repository = context.read<ActivityRepository>();
    final confirmed = await confirmAction(
      context,
      title: 'Delete activity?',
      message: '"$_title" will be removed from your history.',
    );
    if (!confirmed || !mounted) return;
    await repository.delete(widget.activity!.id!);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final metric = _sport.metric;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit activity' : 'Log activity'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(sportIcon(_sport), color: AppColors.accentBright, size: 32),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_title, style: textTheme.headlineSmall),
                    Text(metric.label, style: const TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          if (metric == SportMetric.gps) ...[
            const SizedBox(height: 12),
            const _Hint('Live GPS tracking is coming soon. For now, enter the distance yourself.'),
          ],
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              onTap: _pickDateTime,
              leading: const Icon(Icons.event, color: AppColors.accentBright),
              title: Text('${formatDay(_startedAt)}, ${formatTime(_startedAt)}'),
              subtitle: const Text('When · tap to change',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
          ),
          const SizedBox(height: 12),
          _FieldRow(
            label: 'Duration',
            child: ValueStepper(
              value: _minutes.toDouble(),
              step: 5,
              min: 1,
              max: 1440,
              unit: 'min',
              onChanged: (v) => setState(() => _minutes = v!.round()),
            ),
          ),
          if (metric.hasDistance)
            _FieldRow(
              label: metric == SportMetric.optionalDistance ? 'Distance (optional)' : 'Distance',
              child: ValueStepper(
                value: _distanceKm,
                step: _sport.key.contains('swim') ? 0.1 : 0.5,
                min: 0,
                max: 1000,
                unit: 'km',
                decimal: true,
                format: (v) => v == null || v == 0 ? '–' : formatNumber(double.parse(v.toStringAsFixed(2))),
                onChanged: (v) => setState(() => _distanceKm = v == null || v == 0 ? null : v),
              ),
            ),
          if (metric.hasFloors)
            _FieldRow(
              label: 'Floors',
              child: ValueStepper(
                value: _floors?.toDouble(),
                step: 5,
                min: 0,
                max: 5000,
                format: (v) => v == null || v == 0 ? '–' : '${v.round()}',
                onChanged: (v) => setState(() => _floors = v == null || v == 0 ? null : v.round()),
              ),
            ),
          _FieldRow(
            label: 'Calories (optional)',
            child: ValueStepper(
              value: _calories?.toDouble(),
              step: 10,
              min: 0,
              max: 20000,
              unit: 'kcal',
              format: (v) => v == null || v == 0 ? '–' : '${v.round()}',
              onChanged: (v) => setState(() => _calories = v == null || v == 0 ? null : v.round()),
            ),
          ),
          if (_distanceKm != null && _minutes > 0) ...[
            const SizedBox(height: 4),
            _Hint('Pace: ${_pace(_minutes / _distanceKm!)} per km'),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            maxLines: 4,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Notes',
              hintText: 'How did it go? Anything that happened?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_isEdit ? 'Save changes' : 'Save activity'),
          ),
        ],
      ),
    );
  }

  /// 5.5 -> "5:30"
  static String _pace(double minutesPerKm) {
    final totalSeconds = (minutesPerKm * 60).round();
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '${totalSeconds ~/ 60}:$seconds';
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
          child,
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.info_outline, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}

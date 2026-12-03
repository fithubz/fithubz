import 'package:flutter/material.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/models/exercise_target.dart';
import 'package:fithubz/domain/models/plan_exercise.dart';
import 'package:fithubz/domain/validation_exception.dart';

/// What the target editor returns.
typedef TargetResult = ({ExerciseTarget target, int restSeconds});

/// Opens a form for sets/reps/weight, time, distance or intervals,
/// depending on how the [exercise] is measured.
///
/// Pass [initial] to edit an existing entry. Returns `null` if cancelled.
Future<TargetResult?> showTargetEditor(
  BuildContext context, {
  required Exercise exercise,
  PlanExercise? initial,
}) {
  return showModalBottomSheet<TargetResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _TargetEditorSheet(exercise: exercise, initial: initial),
  );
}

class _TargetEditorSheet extends StatefulWidget {
  const _TargetEditorSheet({required this.exercise, this.initial});

  final Exercise exercise;
  final PlanExercise? initial;

  @override
  State<_TargetEditorSheet> createState() => _TargetEditorSheetState();
}

class _TargetEditorSheetState extends State<_TargetEditorSheet> {
  late final TextEditingController _sets;
  late final TextEditingController _reps;
  late final TextEditingController _weight;
  late final TextEditingController _seconds;
  late final TextEditingController _minutes;
  late final TextEditingController _distance;
  late final TextEditingController _rounds;
  late final TextEditingController _work;
  late final TextEditingController _intervalRest;
  late final TextEditingController _rest;
  String? _error;

  TrackingType get _type => widget.exercise.trackingType;

  /// Cardio and intervals have their rest built in.
  bool get _hasRest => _type == TrackingType.reps || _type == TrackingType.timed;

  @override
  void initState() {
    super.initState();
    // Pre-fill with the existing values, or with sensible defaults.
    final t = widget.initial?.target;
    final weight = t is RepsTarget ? t.weightKg : null;
    final distance = t is CardioTarget ? t.distanceKm : null;

    _sets = _controller(switch (t) {
      RepsTarget(:final sets) => sets,
      TimedTarget(:final sets) => sets,
      _ => 3,
    });
    _reps = _controller(t is RepsTarget ? t.reps : 10);
    _weight = TextEditingController(text: weight == null ? '' : formatNumber(weight));
    _seconds = _controller(t is TimedTarget ? t.seconds : 30);
    _minutes = _controller(t is CardioTarget ? t.minutes : 30);
    _distance = TextEditingController(text: distance == null ? '' : formatNumber(distance));
    _rounds = _controller(t is IntervalTarget ? t.rounds : 8);
    _work = _controller(t is IntervalTarget ? t.workSeconds : 20);
    _intervalRest = _controller(t is IntervalTarget ? t.restSeconds : 10);
    _rest = _controller(widget.initial?.restSeconds ?? (_type == TrackingType.reps ? 90 : 30));
  }

  TextEditingController _controller(int value) => TextEditingController(text: '$value');

  @override
  void dispose() {
    for (final c in [
      _sets, _reps, _weight, _seconds, _minutes, _distance, //
      _rounds, _work, _intervalRest, _rest,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int _requireInt(TextEditingController c, String field) =>
      int.tryParse(c.text.trim()) ??
      (throw ValidationException('Please enter $field as a whole number'));

  /// Empty -> null. Accepts "52,5" as well as "52.5".
  double? _optionalDouble(TextEditingController c, String field) {
    final text = c.text.trim().replaceAll(',', '.');
    if (text.isEmpty) return null;
    return double.tryParse(text) ?? (throw ValidationException('$field must be a number'));
  }

  ExerciseTarget _buildTarget() => switch (_type) {
        TrackingType.reps => RepsTarget(
            sets: _requireInt(_sets, 'the sets'),
            reps: _requireInt(_reps, 'the reps'),
            weightKg: _optionalDouble(_weight, 'Weight'),
          ),
        TrackingType.timed => TimedTarget(
            sets: _requireInt(_sets, 'the sets'),
            seconds: _requireInt(_seconds, 'the seconds'),
          ),
        TrackingType.cardio => CardioTarget(
            minutes: _requireInt(_minutes, 'the minutes'),
            distanceKm: _optionalDouble(_distance, 'Distance'),
          ),
        TrackingType.intervals => IntervalTarget(
            rounds: _requireInt(_rounds, 'the rounds'),
            workSeconds: _requireInt(_work, 'the work time'),
            restSeconds: _requireInt(_intervalRest, 'the rest time'),
          ),
      };

  void _submit() {
    try {
      final target = _buildTarget()..validate();
      final rest = _hasRest ? _requireInt(_rest, 'the rest') : 0;
      if (rest < 0 || rest > 900) {
        throw const ValidationException('Rest must be between 0 and 900 seconds');
      }
      Navigator.pop<TargetResult>(context, (target: target, restSeconds: rest));
    } on ValidationException catch (e) {
      setState(() => _error = e.message);
    }
  }

  List<Widget> _fields() => switch (_type) {
        TrackingType.reps => [
            _pair(_NumberField('Sets', _sets), _NumberField('Reps', _reps)),
            _NumberField(
              'Weight (optional)',
              _weight,
              suffix: 'kg',
              decimal: true,
              helper: 'Negative = assistance, e.g. -20 for band-assisted pull-ups',
            ),
          ],
        TrackingType.timed => [
            _pair(
              _NumberField('Sets', _sets),
              _NumberField('Hold', _seconds, suffix: 's'),
            ),
          ],
        TrackingType.cardio => [
            _pair(
              _NumberField('Duration', _minutes, suffix: 'min'),
              _NumberField('Distance (optional)', _distance, suffix: 'km', decimal: true),
            ),
          ],
        TrackingType.intervals => [
            _NumberField('Rounds', _rounds),
            _pair(
              _NumberField('Work', _work, suffix: 's'),
              _NumberField('Rest', _intervalRest, suffix: 's'),
            ),
          ],
      };

  Widget _pair(Widget a, Widget b) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)],
      );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.exercise.name,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            _type.label,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          for (final field in _fields()) ...[field, const SizedBox(height: 12)],
          if (_hasRest) _NumberField('Rest between sets', _rest, suffix: 's'),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.error)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _submit,
            child: Text(widget.initial == null ? 'Add to plan' : 'Update'),
          ),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField(
    this.label,
    this.controller, {
    this.suffix,
    this.helper,
    this.decimal = false,
  });

  final String label;
  final TextEditingController controller;
  final String? suffix;
  final String? helper;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal, signed: decimal),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        helperText: helper,
        helperMaxLines: 2,
      ),
    );
  }
}

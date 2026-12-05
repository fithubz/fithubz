import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/validation_exception.dart';

/// What the user plans to do for one exercise in a plan.
///
/// Different kinds of exercises are measured differently, so there is one
/// subclass per [TrackingType]. `sealed` means these four are the only
/// possible subclasses, so a `switch` over them is checked by the compiler.
///
/// Targets are immutable: methods like [RepsTarget.addSet] return a *new*
/// target instead of changing this one.
sealed class ExerciseTarget {
  const ExerciseTarget();

  /// The tracking type this target belongs to.
  TrackingType get trackingType;

  /// Short human-readable text, e.g. "4 × 8 @ 50 kg".
  String describe();

  /// Throws a [ValidationException] if a value is out of range.
  void validate();
}

// ----------------------------------------------------------------------------
// Reps (strength, bodyweight, plyometrics, pilates)
// ----------------------------------------------------------------------------

/// One set of a reps exercise, e.g. 10 reps with 40 kg.
///
/// A negative [weightKg] means assistance (e.g. band-assisted pull-ups),
/// `null` means bodyweight only.
final class RepsSet {
  const RepsSet({required this.reps, this.weightKg});

  final int reps;
  final double? weightKg;

  RepsSet withReps(int reps) => RepsSet(reps: reps, weightKg: weightKg);
  RepsSet withWeight(double? weightKg) => RepsSet(reps: reps, weightKg: weightKg);

  @override
  bool operator ==(Object other) =>
      other is RepsSet && other.reps == reps && other.weightKg == weightKg;

  @override
  int get hashCode => Object.hash(reps, weightKg);
}

/// A list of sets, each with its own reps and weight.
final class RepsTarget extends ExerciseTarget {
  RepsTarget(List<RepsSet> sets) : sets = List.unmodifiable(sets);

  /// Every set the same, e.g. 3 × 10 @ 40 kg.
  RepsTarget.uniform({required int sets, required int reps, double? weightKg})
      : this(List.filled(sets.clamp(0, 100), RepsSet(reps: reps, weightKg: weightKg)));

  final List<RepsSet> sets;

  int get setCount => sets.length;

  /// Adds a set that copies the last one (or 10 reps if there is none).
  RepsTarget addSet() => RepsTarget([...sets, sets.isEmpty ? const RepsSet(reps: 10) : sets.last]);

  RepsTarget removeSet(int index) => RepsTarget([...sets]..removeAt(index));

  RepsTarget updateSet(int index, RepsSet set) => RepsTarget([...sets]..[index] = set);

  @override
  TrackingType get trackingType => TrackingType.reps;

  @override
  String describe() {
    if (sets.isEmpty) return 'No sets';
    final first = sets.first;
    if (sets.every((s) => s == first)) {
      return '${sets.length} × ${first.reps}${_weightText(first.weightKg)}';
    }
    final reps = sets.map((s) => s.reps).join('/');
    final weights = sets.map((s) => s.weightKg).whereType<double>().toList();
    if (weights.isEmpty) return '${sets.length} sets · $reps reps';
    weights.sort();
    final range = weights.first == weights.last
        ? '${formatNumber(weights.first)} kg'
        : '${formatNumber(weights.first)}–${formatNumber(weights.last)} kg';
    return '${sets.length} sets · $reps reps · $range';
  }

  static String _weightText(double? weight) {
    if (weight == null || weight == 0) return '';
    if (weight < 0) return ' (−${formatNumber(-weight)} kg assist)';
    return ' @ ${formatNumber(weight)} kg';
  }

  @override
  void validate() {
    _checkRange('Sets', sets.length, 1, 20);
    for (final set in sets) {
      _checkRange('Reps', set.reps, 1, 200);
      final weight = set.weightKg;
      if (weight != null && (weight < -200 || weight > 1000)) {
        throw const ValidationException('Weight must be between -200 and 1000 kg');
      }
    }
  }
}

// ----------------------------------------------------------------------------
// Timed (isometric, yoga, stretching)
// ----------------------------------------------------------------------------

/// A list of sets, each held for a number of seconds.
final class TimedTarget extends ExerciseTarget {
  TimedTarget(List<int> secondsPerSet) : secondsPerSet = List.unmodifiable(secondsPerSet);

  /// Every set the same, e.g. 3 × 45 s.
  TimedTarget.uniform({required int sets, required int seconds})
      : this(List.filled(sets.clamp(0, 100), seconds));

  final List<int> secondsPerSet;

  int get setCount => secondsPerSet.length;

  TimedTarget addSet() => TimedTarget([...secondsPerSet, secondsPerSet.isEmpty ? 30 : secondsPerSet.last]);

  TimedTarget removeSet(int index) => TimedTarget([...secondsPerSet]..removeAt(index));

  TimedTarget updateSet(int index, int seconds) => TimedTarget([...secondsPerSet]..[index] = seconds);

  @override
  TrackingType get trackingType => TrackingType.timed;

  @override
  String describe() {
    if (secondsPerSet.isEmpty) return 'No sets';
    final first = secondsPerSet.first;
    if (secondsPerSet.every((s) => s == first)) {
      return '${secondsPerSet.length} × ${formatSeconds(first)}';
    }
    return '${secondsPerSet.length} sets · ${secondsPerSet.map(formatSeconds).join(' / ')}';
  }

  @override
  void validate() {
    _checkRange('Sets', secondsPerSet.length, 1, 20);
    for (final seconds in secondsPerSet) {
      _checkRange('Seconds', seconds, 1, 3600);
    }
  }
}

// ----------------------------------------------------------------------------
// Cardio (running, cycling, rowing)
// ----------------------------------------------------------------------------

/// A duration and an optional distance, e.g. a run.
final class CardioTarget extends ExerciseTarget {
  const CardioTarget({required this.minutes, this.distanceKm});

  final int minutes;
  final double? distanceKm;

  CardioTarget withMinutes(int minutes) => CardioTarget(minutes: minutes, distanceKm: distanceKm);
  CardioTarget withDistance(double? km) => CardioTarget(minutes: minutes, distanceKm: km);

  @override
  TrackingType get trackingType => TrackingType.cardio;

  @override
  String describe() {
    final distance = distanceKm;
    if (distance == null) return '$minutes min';
    return '$minutes min · ${formatNumber(distance)} km';
  }

  @override
  void validate() {
    _checkRange('Minutes', minutes, 1, 600);
    final distance = distanceKm;
    if (distance != null && (distance <= 0 || distance > 500)) {
      throw const ValidationException('Distance must be between 0 and 500 km');
    }
  }
}

// ----------------------------------------------------------------------------
// Intervals (HIIT, Tabata)
// ----------------------------------------------------------------------------

/// Rounds of work and rest.
final class IntervalTarget extends ExerciseTarget {
  const IntervalTarget({
    required this.rounds,
    required this.workSeconds,
    required this.restSeconds,
  });

  final int rounds;
  final int workSeconds;
  final int restSeconds;

  IntervalTarget copyWith({int? rounds, int? workSeconds, int? restSeconds}) => IntervalTarget(
        rounds: rounds ?? this.rounds,
        workSeconds: workSeconds ?? this.workSeconds,
        restSeconds: restSeconds ?? this.restSeconds,
      );

  @override
  TrackingType get trackingType => TrackingType.intervals;

  @override
  String describe() =>
      '$rounds rounds · ${formatSeconds(workSeconds)} on / ${formatSeconds(restSeconds)} off';

  @override
  void validate() {
    _checkRange('Rounds', rounds, 1, 100);
    _checkRange('Work time', workSeconds, 1, 3600);
    _checkRange('Rest time', restSeconds, 0, 3600);
  }
}

// ----------------------------------------------------------------------------

void _checkRange(String field, int value, int min, int max) {
  if (value < min || value > max) {
    throw ValidationException('$field must be between $min and $max');
  }
}

/// 50.0 -> "50", 52.5 -> "52.5"
String formatNumber(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toString();

/// 45 -> "45 s", 90 -> "1:30 min"
String formatSeconds(int seconds) {
  if (seconds < 60) return '$seconds s';
  final minutes = seconds ~/ 60;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return rest == '00' ? '$minutes min' : '$minutes:$rest min';
}

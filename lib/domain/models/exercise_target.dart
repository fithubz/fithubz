import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/validation_exception.dart';

/// What the user plans to do for one exercise in a plan.
///
/// Different kinds of exercises are measured differently, so there is one
/// subclass per [TrackingType]. `sealed` means these four are the only
/// possible subclasses, so a `switch` over them is checked by the compiler.
sealed class ExerciseTarget {
  const ExerciseTarget();

  /// The tracking type this target belongs to.
  TrackingType get trackingType;

  /// Short human-readable text, e.g. "4 × 8 @ 50 kg".
  String describe();

  /// Throws a [ValidationException] if a value is out of range.
  void validate();
}

/// Sets x reps, optionally with weight.
///
/// A negative [weightKg] means assistance (e.g. band-assisted pull-ups).
final class RepsTarget extends ExerciseTarget {
  const RepsTarget({required this.sets, required this.reps, this.weightKg});

  final int sets;
  final int reps;
  final double? weightKg;

  @override
  TrackingType get trackingType => TrackingType.reps;

  @override
  String describe() {
    final base = '$sets × $reps';
    final weight = weightKg;
    if (weight == null || weight == 0) return base;
    if (weight < 0) return '$base (−${formatNumber(-weight)} kg assist)';
    return '$base @ ${formatNumber(weight)} kg';
  }

  @override
  void validate() {
    _checkRange('Sets', sets, 1, 20);
    _checkRange('Reps', reps, 1, 200);
    final weight = weightKg;
    if (weight != null && (weight < -200 || weight > 1000)) {
      throw const ValidationException('Weight must be between -200 and 1000 kg');
    }
  }
}

/// Sets x seconds, e.g. planks, yoga poses or stretches.
final class TimedTarget extends ExerciseTarget {
  const TimedTarget({required this.sets, required this.seconds});

  final int sets;
  final int seconds;

  @override
  TrackingType get trackingType => TrackingType.timed;

  @override
  String describe() => '$sets × ${formatSeconds(seconds)}';

  @override
  void validate() {
    _checkRange('Sets', sets, 1, 20);
    _checkRange('Seconds', seconds, 1, 3600);
  }
}

/// A duration and an optional distance, e.g. a run.
final class CardioTarget extends ExerciseTarget {
  const CardioTarget({required this.minutes, this.distanceKm});

  final int minutes;
  final double? distanceKm;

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

/// Rounds of work and rest, e.g. HIIT or Tabata.
final class IntervalTarget extends ExerciseTarget {
  const IntervalTarget({
    required this.rounds,
    required this.workSeconds,
    required this.restSeconds,
  });

  final int rounds;
  final int workSeconds;
  final int restSeconds;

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

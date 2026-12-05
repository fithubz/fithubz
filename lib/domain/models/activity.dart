import 'package:fithubz/domain/sports.dart';
import 'package:fithubz/domain/validation_exception.dart';

/// Something the user did, e.g. "Volleyball, 90 min" or "Running, 5 km in
/// 30 min", or a plan they completed. Shown in the history on the
/// Progress tab.
class Activity {
  const Activity({
    this.id,
    required this.sportKey,
    this.title,
    required this.startedAt,
    required this.durationMinutes,
    this.distanceKm,
    this.floors,
    this.calories,
    this.notes = '',
    this.planId,
  });

  /// Database id, `null` until saved.
  final int? id;

  /// Key of the [Sport] in the [Sports] catalog.
  final String sportKey;

  /// Optional name, e.g. the plan's name when a plan was completed.
  final String? title;
  final DateTime startedAt;
  final int durationMinutes;
  final double? distanceKm;
  final int? floors;
  final int? calories;

  /// Free text, e.g. "knee hurt a bit" or "new personal best".
  final String notes;

  /// The plan that was completed, if any.
  final int? planId;

  Sport get sport => Sports.byKey(sportKey);

  /// What is shown as the activity's name.
  String get displayName => title ?? sport.name;

  /// Minutes per km, only for activities with a distance.
  double? get paceMinutesPerKm {
    final km = distanceKm;
    if (km == null || km <= 0) return null;
    return durationMinutes / km;
  }

  Activity withId(int id) => Activity(
        id: id,
        sportKey: sportKey,
        title: title,
        startedAt: startedAt,
        durationMinutes: durationMinutes,
        distanceKm: distanceKm,
        floors: floors,
        calories: calories,
        notes: notes,
        planId: planId,
      );

  /// Throws a [ValidationException] if a value is out of range.
  void validate() {
    if (durationMinutes < 1 || durationMinutes > 1440) {
      throw const ValidationException('Duration must be between 1 minute and 24 hours');
    }
    final km = distanceKm;
    if (km != null && (km <= 0 || km > 1000)) {
      throw const ValidationException('Distance must be between 0 and 1000 km');
    }
    final f = floors;
    if (f != null && (f < 1 || f > 5000)) {
      throw const ValidationException('Floors must be between 1 and 5000');
    }
    final kcal = calories;
    if (kcal != null && (kcal < 1 || kcal > 20000)) {
      throw const ValidationException('Calories must be between 1 and 20000');
    }
    if (startedAt.isAfter(DateTime.now().add(const Duration(minutes: 5)))) {
      throw const ValidationException('An activity cannot be in the future');
    }
  }
}

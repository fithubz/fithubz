import 'package:fithubz/domain/models/enums.dart';

/// One exercise from the library, for example "Bench Press" or "Plank".
///
/// An exercise only describes *what* is done. *How much* (sets, reps,
/// time, ...) is stored per plan in [ExerciseTarget].
class Exercise {
  const Exercise({
    this.id,
    required this.name,
    required this.category,
    required this.trackingType,
    required this.primaryMuscle,
    this.equipment = Equipment.none,
    this.instructions = '',
    this.isCustom = false,
  });

  /// Database id, `null` until the exercise is saved.
  final int? id;
  final String name;
  final ExerciseCategory category;
  final TrackingType trackingType;
  final MuscleGroup primaryMuscle;
  final Equipment equipment;

  /// Step-by-step description of how to perform the exercise.
  final String instructions;

  /// `true` if the user created it, `false` for built-in exercises.
  final bool isCustom;

  Exercise copyWith({int? id}) => Exercise(
        id: id ?? this.id,
        name: name,
        category: category,
        trackingType: trackingType,
        primaryMuscle: primaryMuscle,
        equipment: equipment,
        instructions: instructions,
        isCustom: isCustom,
      );

  @override
  bool operator ==(Object other) =>
      other is Exercise && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  @override
  String toString() => 'Exercise($name)';
}

import 'package:fithubz/domain/models/enums.dart';
import 'package:fithubz/domain/models/exercise.dart';
import 'package:fithubz/domain/sports.dart';

/// Shortcut for a built-in exercise. The tracking type comes from the
/// category unless [tracking] is given.
Exercise _e(
  String name,
  ExerciseCategory category,
  MuscleGroup muscle,
  Equipment equipment,
  String instructions, {
  TrackingType? tracking,
}) =>
    Exercise(
      name: name,
      category: category,
      trackingType: tracking ?? category.defaultTracking,
      primaryMuscle: muscle,
      equipment: equipment,
      instructions: instructions,
    );

const _strength = ExerciseCategory.strength;
const _bodyweight = ExerciseCategory.bodyweight;
const _plyo = ExerciseCategory.plyometrics;
const _iso = ExerciseCategory.isometric;
const _cardio = ExerciseCategory.cardio;
const _running = ExerciseCategory.running;
const _hiit = ExerciseCategory.hiit;
const _yoga = ExerciseCategory.yoga;
const _pilates = ExerciseCategory.pilates;
const _mobility = ExerciseCategory.mobility;

/// The built-in exercise library, inserted into the database on first start:
/// the exercises below plus every sport from the [Sports] catalog.
final List<Exercise> exerciseSeed = [..._exercises, ..._sportExercises()];

/// Sports become exercises too, so they can be part of a plan
/// (e.g. "Volleyball 90 min"). Workout types like "HIIT" or "Strength
/// training" are left out, and sports that already exist as an exercise
/// (e.g. "Cycling") are skipped.
List<Exercise> _sportExercises() {
  final existing = {for (final e in _exercises) e.name.toLowerCase()};
  return [
    for (final sport in Sports.all)
      if (sport.group != SportGroup.strengthFitness &&
          sport.group != SportGroup.other &&
          !existing.contains(sport.name.toLowerCase()))
        Exercise(
          name: sport.name,
          category: _categoryOf(sport),
          trackingType: TrackingType.cardio,
          primaryMuscle: switch (sport.group) {
            SportGroup.combatSports || SportGroup.outdoor || SportGroup.mindBody =>
              MuscleGroup.fullBody,
            _ => MuscleGroup.cardiovascular,
          },
          instructions: sport.metric.hasDistance
              ? 'Enter the time, and the distance if you like.'
              : 'Enter the time you spent.',
        ),
  ];
}

ExerciseCategory _categoryOf(Sport sport) {
  if (sport.key.contains('running')) return ExerciseCategory.running;
  return switch (sport.group) {
    SportGroup.cardio => ExerciseCategory.cardio,
    SportGroup.mindBody => ExerciseCategory.yoga,
    SportGroup.ballSports => ExerciseCategory.ballSports,
    SportGroup.racketSports => ExerciseCategory.racketSports,
    SportGroup.waterSports => ExerciseCategory.waterSports,
    SportGroup.winterSports => ExerciseCategory.winterSports,
    SportGroup.combatSports => ExerciseCategory.combatSports,
    SportGroup.dance => ExerciseCategory.dance,
    SportGroup.outdoor => ExerciseCategory.outdoor,
    SportGroup.strengthFitness || SportGroup.other => ExerciseCategory.cardio,
  };
}

final List<Exercise> _exercises = [
  // ------------------------------------------------------------- strength
  _e('Bench Press', _strength, MuscleGroup.chest, Equipment.barbell,
      'Lie on the bench, grip slightly wider than shoulders. Lower the bar to mid-chest, then press it back up.'),
  _e('Incline Dumbbell Press', _strength, MuscleGroup.chest, Equipment.dumbbell,
      'Set the bench to about 30°. Press the dumbbells up over your upper chest and lower them with control.'),
  _e('Overhead Press', _strength, MuscleGroup.shoulders, Equipment.barbell,
      'Stand tall, bar at collarbone height. Press it straight overhead, keeping your core and glutes tight.'),
  _e('Dumbbell Shoulder Press', _strength, MuscleGroup.shoulders, Equipment.dumbbell,
      'Seated or standing, press the dumbbells from shoulder height until your arms are straight.'),
  _e('Lateral Raise', _strength, MuscleGroup.shoulders, Equipment.dumbbell,
      'With a slight bend in the elbows, raise the dumbbells out to the sides up to shoulder height.'),
  _e('Face Pull', _strength, MuscleGroup.shoulders, Equipment.cable,
      'Pull the rope towards your face, elbows high, and squeeze your shoulder blades together.'),
  _e('Barbell Row', _strength, MuscleGroup.back, Equipment.barbell,
      'Hinge forward with a flat back. Pull the bar to your lower ribs and lower it slowly.'),
  _e('Lat Pulldown', _strength, MuscleGroup.back, Equipment.cable,
      'Pull the bar down to your upper chest, leading with the elbows. Control the way up.'),
  _e('Seated Cable Row', _strength, MuscleGroup.back, Equipment.cable,
      'Sit tall, pull the handle to your stomach and squeeze your shoulder blades.'),
  _e('Deadlift', _strength, MuscleGroup.hamstrings, Equipment.barbell,
      'Bar over mid-foot, flat back. Push the floor away and stand up, keeping the bar close to your legs.'),
  _e('Romanian Deadlift', _strength, MuscleGroup.hamstrings, Equipment.barbell,
      'Slight knee bend, push your hips back and lower the bar along your legs until you feel the hamstrings stretch.'),
  _e('Back Squat', _strength, MuscleGroup.quads, Equipment.barbell,
      'Bar on your upper back. Sit down between your heels until thighs are parallel, then drive up.'),
  _e('Goblet Squat', _strength, MuscleGroup.quads, Equipment.dumbbell,
      'Hold a dumbbell at your chest and squat deep, keeping your chest up and knees out.'),
  _e('Leg Press', _strength, MuscleGroup.quads, Equipment.machine,
      'Feet shoulder-width on the platform. Lower until knees are at 90°, then press up without locking.'),
  _e('Walking Lunge', _strength, MuscleGroup.quads, Equipment.dumbbell,
      'Step forward and lower the back knee towards the floor. Push through the front heel into the next step.'),
  _e('Hip Thrust', _strength, MuscleGroup.glutes, Equipment.barbell,
      'Upper back on a bench, bar on your hips. Drive the hips up and squeeze the glutes at the top.'),
  _e('Leg Curl', _strength, MuscleGroup.hamstrings, Equipment.machine,
      'Curl the pad towards your glutes and lower it slowly.'),
  _e('Calf Raise', _strength, MuscleGroup.calves, Equipment.machine,
      'Rise onto your toes as high as possible, pause, and lower your heels below the platform.'),
  _e('Bicep Curl', _strength, MuscleGroup.biceps, Equipment.dumbbell,
      'Elbows at your sides, curl the dumbbells up and lower them slowly.'),
  _e('Hammer Curl', _strength, MuscleGroup.forearms, Equipment.dumbbell,
      'Like a bicep curl, but with palms facing each other.'),
  _e('Triceps Pushdown', _strength, MuscleGroup.triceps, Equipment.cable,
      'Elbows pinned to your sides, push the bar down until your arms are straight.'),
  _e('Overhead Triceps Extension', _strength, MuscleGroup.triceps, Equipment.dumbbell,
      'Hold one dumbbell overhead with both hands, lower it behind your head and extend again.'),
  _e('Kettlebell Swing', _strength, MuscleGroup.glutes, Equipment.kettlebell,
      'Hinge at the hips and swing the kettlebell to chest height by snapping your hips forward.'),

  // ----------------------------------------------------------- bodyweight
  _e('Push-up', _bodyweight, MuscleGroup.chest, Equipment.none,
      'Hands under shoulders, body in a straight line. Lower your chest to the floor and push back up.'),
  _e('Knee Push-up', _bodyweight, MuscleGroup.chest, Equipment.mat,
      'A push-up with your knees on the floor. Keep a straight line from knees to head.'),
  _e('Pull-up', _bodyweight, MuscleGroup.back, Equipment.pullUpBar,
      'Hang with an overhand grip and pull your chin over the bar. Lower yourself all the way down.'),
  _e('Band-Assisted Pull-up', _bodyweight, MuscleGroup.back, Equipment.band,
      'Loop a resistance band over the bar and put a foot or knee in it. Enter the band help as negative weight.'),
  _e('Chin-up', _bodyweight, MuscleGroup.biceps, Equipment.pullUpBar,
      'Like a pull-up, but with palms facing you.'),
  _e('Dip', _bodyweight, MuscleGroup.triceps, Equipment.bench,
      'Hands on a bench behind you, lower your body by bending the elbows and push back up.'),
  _e('Bodyweight Squat', _bodyweight, MuscleGroup.quads, Equipment.none,
      'Feet shoulder-width apart, sit back and down, then stand up.'),
  _e('Glute Bridge', _bodyweight, MuscleGroup.glutes, Equipment.mat,
      'Lie on your back, knees bent. Lift your hips until your body forms a straight line.'),
  _e('Inverted Row', _bodyweight, MuscleGroup.back, Equipment.pullUpBar,
      'Hang under a low bar or table, body straight, and pull your chest to it.'),
  _e('Hanging Knee Raise', _bodyweight, MuscleGroup.core, Equipment.pullUpBar,
      'Hang from the bar and pull your knees up towards your chest without swinging.'),
  _e('Crunch', _bodyweight, MuscleGroup.core, Equipment.mat,
      'Lie on your back, knees bent, and curl your shoulders off the floor.'),
  _e('Russian Twist', _bodyweight, MuscleGroup.core, Equipment.mat,
      'Sit leaning back with feet lifted and rotate your torso from side to side. Each side counts as one rep.'),
  _e('Mountain Climber', _bodyweight, MuscleGroup.core, Equipment.none,
      'From a high plank, drive your knees towards your chest one after the other.'),

  // ---------------------------------------------------------- plyometrics
  _e('Jump Squat', _plyo, MuscleGroup.quads, Equipment.none,
      'Squat down and jump as high as you can. Land softly and go straight into the next rep.'),
  _e('Box Jump', _plyo, MuscleGroup.quads, Equipment.bench,
      'Jump onto a sturdy box or bench, land softly with bent knees and step back down.'),
  _e('Burpee', _plyo, MuscleGroup.fullBody, Equipment.none,
      'Squat, kick your feet back into a plank, do a push-up, jump the feet in and jump up.'),
  _e('Jumping Lunge', _plyo, MuscleGroup.quads, Equipment.none,
      'From a lunge, jump and switch legs in the air. Land softly in the opposite lunge.'),
  _e('Skater Jump', _plyo, MuscleGroup.glutes, Equipment.none,
      'Leap sideways from one foot to the other, like a speed skater.'),
  _e('Plyo Push-up', _plyo, MuscleGroup.chest, Equipment.none,
      'Push up explosively so your hands leave the floor. Land with soft elbows.'),

  // ------------------------------------------------------------ isometric
  _e('Plank', _iso, MuscleGroup.core, Equipment.mat,
      'Forearms on the floor, body in a straight line from head to heels. Hold and breathe.'),
  _e('Side Plank', _iso, MuscleGroup.core, Equipment.mat,
      'On one forearm, lift your hips so your body forms a straight line. Hold each side.'),
  _e('Wall Sit', _iso, MuscleGroup.quads, Equipment.none,
      'Back against a wall, slide down until your knees are at 90° and hold.'),
  _e('Hollow Body Hold', _iso, MuscleGroup.core, Equipment.mat,
      'Lie on your back, lift shoulders and legs a few centimetres off the floor and press your lower back down.'),
  _e('Dead Hang', _iso, MuscleGroup.forearms, Equipment.pullUpBar,
      'Hang from the bar with straight arms and active shoulders. Great for grip and pull-up progress.'),
  _e('Glute Bridge Hold', _iso, MuscleGroup.glutes, Equipment.mat,
      'Hold the top position of a glute bridge and keep squeezing.'),

  // --------------------------------------------------------------- cardio
  _e('Cycling', _cardio, MuscleGroup.cardiovascular, Equipment.cardioMachine,
      'Bike or stationary bike at a steady pace.'),
  _e('Rowing Machine', _cardio, MuscleGroup.cardiovascular, Equipment.cardioMachine,
      'Push with the legs first, then lean back slightly and pull the handle to your ribs.'),
  _e('Jump Rope', _cardio, MuscleGroup.cardiovascular, Equipment.none,
      'Small, quick jumps on the balls of your feet, turning the rope with your wrists.'),
  _e('Stair Climber', _cardio, MuscleGroup.cardiovascular, Equipment.cardioMachine,
      'Climb at a steady pace without leaning on the handles.'),
  _e('Brisk Walk', _cardio, MuscleGroup.cardiovascular, Equipment.none,
      'Walk fast enough that talking gets slightly harder.'),

  // -------------------------------------------------------------- running
  _e('Easy Run', _running, MuscleGroup.cardiovascular, Equipment.none,
      'Relaxed pace where you can still talk in full sentences. Walk breaks are fine.'),
  _e('Tempo Run', _running, MuscleGroup.cardiovascular, Equipment.none,
      'Comfortably hard pace you could hold for about an hour. Warm up and cool down easy.'),
  _e('Long Run', _running, MuscleGroup.cardiovascular, Equipment.none,
      'Your longest run of the week at an easy pace.'),
  _e('Treadmill Run', _running, MuscleGroup.cardiovascular, Equipment.cardioMachine,
      'Run on the treadmill. Set a 1% incline to feel more like outdoor running.'),
  _e('Run Intervals', _running, MuscleGroup.cardiovascular, Equipment.none,
      'Fast running phases followed by walking or slow jogging to recover.',
      tracking: TrackingType.intervals),

  // ----------------------------------------------------------------- HIIT
  _e('Burpee Tabata', _hiit, MuscleGroup.fullBody, Equipment.none,
      'Burpees for 20 seconds, rest 10 seconds, 8 rounds.'),
  _e('Jumping Jacks Intervals', _hiit, MuscleGroup.cardiovascular, Equipment.none,
      'Jumping jacks as fast as possible during the work phase.'),
  _e('Mountain Climber Intervals', _hiit, MuscleGroup.core, Equipment.none,
      'Fast mountain climbers during the work phase, full rest in between.'),
  _e('Kettlebell Swing Intervals', _hiit, MuscleGroup.glutes, Equipment.kettlebell,
      'Powerful kettlebell swings during the work phase.'),

  // ----------------------------------------------------------------- yoga
  _e('Downward Dog', _yoga, MuscleGroup.hamstrings, Equipment.mat,
      'Hands and feet on the mat, hips high, form an upside-down V. Press your heels towards the floor.'),
  _e('Warrior II', _yoga, MuscleGroup.quads, Equipment.mat,
      'Wide stance, front knee bent over the ankle, arms stretched out to the sides. Hold each side.'),
  _e("Child's Pose", _yoga, MuscleGroup.back, Equipment.mat,
      'Kneel, sit back on your heels and stretch your arms forward on the mat. Breathe slowly.'),
  _e('Cobra Pose', _yoga, MuscleGroup.back, Equipment.mat,
      'Lying on your stomach, press your hands down and gently lift your chest.'),
  _e('Tree Pose', _yoga, MuscleGroup.core, Equipment.mat,
      'Stand on one leg, place the other foot on your inner calf or thigh, hands at your chest.'),
  _e('Pigeon Pose', _yoga, MuscleGroup.glutes, Equipment.mat,
      'One leg bent in front of you, the other stretched back. Sink your hips down. Hold each side.'),
  _e('Sun Salutation', _yoga, MuscleGroup.fullBody, Equipment.mat,
      'Flow from standing to forward fold, plank, cobra and downward dog and back. One flow = one rep.',
      tracking: TrackingType.reps),

  // -------------------------------------------------------------- pilates
  _e('The Hundred', _pilates, MuscleGroup.core, Equipment.mat,
      'Head and legs lifted, pump your arms up and down. Breathe in for 5 pumps, out for 5. Count to 100.'),
  _e('Roll-up', _pilates, MuscleGroup.core, Equipment.mat,
      'From lying flat, roll up vertebra by vertebra to reach your toes, then roll back down slowly.'),
  _e('Single Leg Stretch', _pilates, MuscleGroup.core, Equipment.mat,
      'Head lifted, pull one knee in while the other leg extends. Switch legs.'),
  _e('Leg Circles', _pilates, MuscleGroup.glutes, Equipment.mat,
      'Lying on your back, one leg up, draw small controlled circles with it. Both directions.'),
  _e('Swimming', _pilates, MuscleGroup.back, Equipment.mat,
      'Lying on your stomach, lift arms and legs and flutter them like swimming.'),
  _e('Pilates Teaser', _pilates, MuscleGroup.core, Equipment.mat,
      'Balance on your sit bones in a V shape, legs and arms lifted. Roll down and up with control.'),

  // ------------------------------------------------------------- mobility
  _e('Hamstring Stretch', _mobility, MuscleGroup.hamstrings, Equipment.mat,
      'Sit with one leg straight and reach towards your toes with a flat back. Hold each side.'),
  _e('Hip Flexor Stretch', _mobility, MuscleGroup.quads, Equipment.mat,
      'Kneel in a lunge, tuck your pelvis and shift forward until you feel the stretch at the front of the hip.'),
  _e('Cat-Cow', _mobility, MuscleGroup.back, Equipment.mat,
      'On hands and knees, alternate between rounding and arching your back with your breath.',
      tracking: TrackingType.reps),
  _e("World's Greatest Stretch", _mobility, MuscleGroup.fullBody, Equipment.mat,
      'Lunge, place the hand inside the front foot and rotate the other arm to the ceiling. Alternate sides.',
      tracking: TrackingType.reps),
  _e('Shoulder Dislocates', _mobility, MuscleGroup.shoulders, Equipment.band,
      'Hold a band wide in front of you and move it over your head to behind your back with straight arms.',
      tracking: TrackingType.reps),
  _e('Thoracic Rotation', _mobility, MuscleGroup.back, Equipment.mat,
      'On hands and knees, place one hand behind your head and rotate the elbow up to the ceiling.',
      tracking: TrackingType.reps),
];

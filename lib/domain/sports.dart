/// The catalog of sports that can be logged as activities and added to
/// plans, like in the big fitness tracking apps.
library;

/// What is recorded for a sport.
enum SportMetric {
  time('Time only', hasDistance: false, hasFloors: false),
  distance('Distance and time', hasDistance: true, hasFloors: false),
  gps('Distance and time, with GPS', hasDistance: true, hasFloors: false),
  optionalDistance('Time, distance if you like', hasDistance: true, hasFloors: false),
  floors('Floors and time', hasDistance: false, hasFloors: true);

  const SportMetric(this.label, {required this.hasDistance, required this.hasFloors});

  final String label;
  final bool hasDistance;
  final bool hasFloors;
}

/// Groups for the filter chips.
enum SportGroup {
  cardio('Cardio'),
  strengthFitness('Strength & fitness'),
  mindBody('Mind & body'),
  ballSports('Ball sports'),
  racketSports('Racket sports'),
  waterSports('Water sports'),
  winterSports('Winter sports'),
  combatSports('Combat sports'),
  dance('Dance'),
  outdoor('Outdoor'),
  other('Other');

  const SportGroup(this.label);

  final String label;
}

/// One sport, e.g. "Volleyball" (time only) or "Running" (GPS).
///
/// [key] is stored in the database, so it must never change.
class Sport {
  const Sport(this.key, this.name, this.group, this.metric);

  final String key;
  final String name;
  final SportGroup group;
  final SportMetric metric;

  @override
  String toString() => 'Sport($key)';
}

/// All sports, in alphabetical order.
abstract final class Sports {
  static const other = Sport('other', 'Other', SportGroup.other, SportMetric.optionalDistance);
  static const strengthTraining =
      Sport('strength_training', 'Strength training', SportGroup.strengthFitness, SportMetric.time);

  static const List<Sport> all = [
    Sport('american_football', 'American football', SportGroup.ballSports, SportMetric.time),
    Sport('archery', 'Archery', SportGroup.outdoor, SportMetric.time),
    Sport('badminton', 'Badminton', SportGroup.racketSports, SportMetric.time),
    Sport('ballet', 'Ballet', SportGroup.dance, SportMetric.time),
    Sport('barre', 'Barre', SportGroup.mindBody, SportMetric.time),
    Sport('baseball', 'Baseball', SportGroup.ballSports, SportMetric.time),
    Sport('basketball', 'Basketball', SportGroup.ballSports, SportMetric.time),
    Sport('beach_volleyball', 'Beach volleyball', SportGroup.ballSports, SportMetric.time),
    Sport('bootcamp', 'Bootcamp', SportGroup.strengthFitness, SportMetric.time),
    Sport('bouldering', 'Bouldering', SportGroup.outdoor, SportMetric.time),
    Sport('boxing', 'Boxing', SportGroup.combatSports, SportMetric.time),
    Sport('breathwork', 'Breathwork', SportGroup.mindBody, SportMetric.time),
    Sport('calisthenics', 'Calisthenics', SportGroup.strengthFitness, SportMetric.time),
    Sport('cheerleading', 'Cheerleading', SportGroup.dance, SportMetric.time),
    Sport('circuit_training', 'Circuit training', SportGroup.strengthFitness, SportMetric.time),
    Sport('climbing', 'Climbing', SportGroup.outdoor, SportMetric.time),
    Sport('core_training', 'Core training', SportGroup.strengthFitness, SportMetric.time),
    Sport('cricket', 'Cricket', SportGroup.ballSports, SportMetric.time),
    Sport('cross_country_skiing', 'Cross-country skiing', SportGroup.winterSports, SportMetric.gps),
    Sport('cross_trainer', 'Cross trainer', SportGroup.cardio, SportMetric.distance),
    Sport('cross_training', 'Cross training', SportGroup.strengthFitness, SportMetric.time),
    Sport('cycling', 'Cycling', SportGroup.cardio, SportMetric.gps),
    Sport('dance_fitness', 'Dance fitness', SportGroup.dance, SportMetric.time),
    Sport('dancing', 'Dancing', SportGroup.dance, SportMetric.time),
    Sport('disc_golf', 'Disc golf', SportGroup.outdoor, SportMetric.optionalDistance),
    Sport('diving', 'Diving', SportGroup.waterSports, SportMetric.time),
    Sport('e_bike', 'E-bike', SportGroup.cardio, SportMetric.gps),
    Sport('fencing', 'Fencing', SportGroup.combatSports, SportMetric.time),
    Sport('field_hockey', 'Field hockey', SportGroup.ballSports, SportMetric.time),
    Sport('fitness_class', 'Fitness class', SportGroup.strengthFitness, SportMetric.time),
    Sport('floorball', 'Floorball', SportGroup.ballSports, SportMetric.time),
    Sport('football', 'Football', SportGroup.ballSports, SportMetric.time),
    Sport('functional_training', 'Functional training', SportGroup.strengthFitness, SportMetric.time),
    Sport('golf', 'Golf', SportGroup.ballSports, SportMetric.optionalDistance),
    Sport('gymnastics', 'Gymnastics', SportGroup.strengthFitness, SportMetric.time),
    Sport('handball', 'Handball', SportGroup.ballSports, SportMetric.time),
    Sport('hiit', 'HIIT', SportGroup.strengthFitness, SportMetric.time),
    Sport('hiking', 'Hiking', SportGroup.outdoor, SportMetric.gps),
    Sport('hip_hop_dance', 'Hip hop dance', SportGroup.dance, SportMetric.time),
    Sport('horse_riding', 'Horse riding', SportGroup.outdoor, SportMetric.optionalDistance),
    Sport('hyrox', 'Hyrox', SportGroup.strengthFitness, SportMetric.time),
    Sport('ice_hockey', 'Ice hockey', SportGroup.winterSports, SportMetric.time),
    Sport('ice_skating', 'Ice skating', SportGroup.winterSports, SportMetric.time),
    Sport('indoor_cycling', 'Indoor cycling', SportGroup.cardio, SportMetric.optionalDistance),
    Sport('inline_skating', 'Inline skating', SportGroup.cardio, SportMetric.distance),
    Sport('jiu_jitsu', 'Jiu-jitsu', SportGroup.combatSports, SportMetric.time),
    Sport('judo', 'Judo', SportGroup.combatSports, SportMetric.time),
    Sport('jump_rope', 'Jump rope', SportGroup.cardio, SportMetric.time),
    Sport('karate', 'Karate', SportGroup.combatSports, SportMetric.time),
    Sport('kayaking', 'Kayaking', SportGroup.waterSports, SportMetric.distance),
    Sport('kettlebell_training', 'Kettlebell training', SportGroup.strengthFitness, SportMetric.time),
    Sport('kickboxing', 'Kickboxing', SportGroup.combatSports, SportMetric.time),
    Sport('kitesurfing', 'Kitesurfing', SportGroup.waterSports, SportMetric.time),
    Sport('martial_arts', 'Martial arts', SportGroup.combatSports, SportMetric.time),
    Sport('meditation', 'Meditation', SportGroup.mindBody, SportMetric.time),
    Sport('mma', 'MMA', SportGroup.combatSports, SportMetric.time),
    Sport('mobility', 'Mobility', SportGroup.mindBody, SportMetric.time),
    Sport('mountain_biking', 'Mountain biking', SportGroup.outdoor, SportMetric.gps),
    Sport('nordic_walking', 'Nordic walking', SportGroup.cardio, SportMetric.gps),
    Sport('open_water_swimming', 'Open water swimming', SportGroup.waterSports, SportMetric.gps),
    Sport('padel', 'Padel', SportGroup.racketSports, SportMetric.time),
    Sport('paragliding', 'Paragliding', SportGroup.outdoor, SportMetric.time),
    Sport('parkour', 'Parkour', SportGroup.outdoor, SportMetric.time),
    Sport('pickleball', 'Pickleball', SportGroup.racketSports, SportMetric.time),
    Sport('pilates_class', 'Pilates class', SportGroup.mindBody, SportMetric.time),
    Sport('roller_skating', 'Roller skating', SportGroup.cardio, SportMetric.distance),
    Sport('rowing', 'Rowing (boat)', SportGroup.waterSports, SportMetric.gps),
    Sport('rowing_machine', 'Rowing machine', SportGroup.cardio, SportMetric.distance),
    Sport('rugby', 'Rugby', SportGroup.ballSports, SportMetric.time),
    Sport('running', 'Running', SportGroup.cardio, SportMetric.gps),
    Sport('sailing', 'Sailing', SportGroup.waterSports, SportMetric.time),
    Sport('skateboarding', 'Skateboarding', SportGroup.outdoor, SportMetric.time),
    Sport('ski_erg', 'Ski Erg', SportGroup.cardio, SportMetric.distance),
    Sport('ski_touring', 'Ski touring', SportGroup.winterSports, SportMetric.gps),
    Sport('skiing', 'Skiing', SportGroup.winterSports, SportMetric.time),
    Sport('sledding', 'Sledding', SportGroup.winterSports, SportMetric.time),
    Sport('snowboarding', 'Snowboarding', SportGroup.winterSports, SportMetric.time),
    Sport('snowshoeing', 'Snowshoeing', SportGroup.winterSports, SportMetric.gps),
    Sport('spinning', 'Spinning class', SportGroup.cardio, SportMetric.time),
    Sport('squash', 'Squash', SportGroup.racketSports, SportMetric.time),
    Sport('stair_climber', 'Stairmaster', SportGroup.cardio, SportMetric.floors),
    Sport('stand_up_paddling', 'Stand-up paddling', SportGroup.waterSports, SportMetric.distance),
    Sport('stretching', 'Stretching', SportGroup.mindBody, SportMetric.time),
    strengthTraining,
    Sport('surfing', 'Surfing', SportGroup.waterSports, SportMetric.time),
    Sport('swimming', 'Swimming', SportGroup.waterSports, SportMetric.distance),
    Sport('table_tennis', 'Table tennis', SportGroup.racketSports, SportMetric.time),
    Sport('tai_chi', 'Tai chi', SportGroup.mindBody, SportMetric.time),
    Sport('taekwondo', 'Taekwondo', SportGroup.combatSports, SportMetric.time),
    Sport('tennis', 'Tennis', SportGroup.racketSports, SportMetric.time),
    Sport('trail_running', 'Trail running', SportGroup.outdoor, SportMetric.gps),
    Sport('trampoline', 'Trampoline', SportGroup.outdoor, SportMetric.time),
    Sport('treadmill', 'Treadmill', SportGroup.cardio, SportMetric.optionalDistance),
    Sport('ultimate_frisbee', 'Ultimate frisbee', SportGroup.ballSports, SportMetric.time),
    Sport('volleyball', 'Volleyball', SportGroup.ballSports, SportMetric.time),
    Sport('wakeboarding', 'Wakeboarding', SportGroup.waterSports, SportMetric.time),
    Sport('walking', 'Walking', SportGroup.cardio, SportMetric.gps),
    Sport('water_aerobics', 'Water aerobics', SportGroup.waterSports, SportMetric.time),
    Sport('water_polo', 'Water polo', SportGroup.waterSports, SportMetric.time),
    Sport('weightlifting', 'Weightlifting', SportGroup.strengthFitness, SportMetric.time),
    Sport('windsurfing', 'Windsurfing', SportGroup.waterSports, SportMetric.time),
    Sport('wrestling', 'Wrestling', SportGroup.combatSports, SportMetric.time),
    Sport('yoga_class', 'Yoga class', SportGroup.mindBody, SportMetric.time),
    Sport('zumba', 'Zumba', SportGroup.dance, SportMetric.time),
    other,
  ];

  static final Map<String, Sport> _byKey = {for (final s in all) s.key: s};

  /// The sport with [key], or [other] if it is unknown.
  static Sport byKey(String key) => _byKey[key] ?? other;
}

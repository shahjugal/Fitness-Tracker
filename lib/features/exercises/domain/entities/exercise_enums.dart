extension type const ExerciseId(String value);

enum MuscleGroup {
  chest('Chest'),
  back('Back'),
  shoulders('Shoulders'),
  biceps('Biceps'),
  triceps('Triceps'),
  forearms('Forearms'),
  quadriceps('Quadriceps'),
  hamstrings('Hamstrings'),
  glutes('Glutes'),
  calves('Calves'),
  core('Core'),
  fullBody('Full Body'),
  cardio('Cardio');

  MuscleGroup(this.displayName);
  final String displayName;

  static MuscleGroup fromKey(String key) {
    for (final value in MuscleGroup.values) {
      if (value.name == key) return value;
    }
    return MuscleGroup.fullBody;
  }
}

enum EquipmentType {
  barbell('Barbell'),
  dumbbell('Dumbbell'),
  machine('Machine'),
  cable('Cable'),
  bodyweight('Bodyweight'),
  kettlebell('Kettlebell'),
  resistanceBand('Resistance Band'),
  other('Other');

  EquipmentType(this.displayName);
  final String displayName;

  static EquipmentType fromKey(String key) {
    for (final value in EquipmentType.values) {
      if (value.name == key) return value;
    }
    return EquipmentType.other;
  }
}

enum ExerciseCategory {
  weightedReps('Weight & Reps'),
  bodyweightReps('Bodyweight Reps'),
  duration('Duration'),
  distanceDuration('Distance & Time');

  ExerciseCategory(this.displayName);
  final String displayName;

  static ExerciseCategory fromKey(String key) {
    for (final value in ExerciseCategory.values) {
      if (value.name == key) return value;
    }
    return ExerciseCategory.weightedReps;
  }
}

import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';

/// Original, clean-room catalog covering 80+ core resistance, bodyweight,
/// core, mobility, and cardio exercises across all muscle groups & equipment.
abstract final class ExerciseSeedCatalog {
  static const List<ExerciseEntity> defaults = [
    // Chest
    ExerciseEntity(id: ExerciseId('ex_bench_press_barbell'), name: 'Bench Press (Barbell)', primaryMuscle: MuscleGroup.chest, secondaryMuscles: [MuscleGroup.triceps, MuscleGroup.shoulders], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps, instructions: 'Lie flat, grip slightly outside shoulders, lower bar to mid-chest, and press upward with control.'),
    ExerciseEntity(id: ExerciseId('ex_incline_barbell_press'), name: 'Incline Bench Press (Barbell)', primaryMuscle: MuscleGroup.chest, secondaryMuscles: [MuscleGroup.shoulders, MuscleGroup.triceps], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_decline_barbell_press'), name: 'Decline Bench Press (Barbell)', primaryMuscle: MuscleGroup.chest, secondaryMuscles: [MuscleGroup.triceps], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_flat_db_press'), name: 'Bench Press (Dumbbell)', primaryMuscle: MuscleGroup.chest, secondaryMuscles: [MuscleGroup.triceps, MuscleGroup.shoulders], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_incline_db_press'), name: 'Incline Bench Press (Dumbbell)', primaryMuscle: MuscleGroup.chest, secondaryMuscles: [MuscleGroup.shoulders, MuscleGroup.triceps], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps, instructions: 'Set bench to 30 degrees, lower dumbbells to upper chest with elbows slightly tucked, and press up.'),
    ExerciseEntity(id: ExerciseId('ex_db_fly'), name: 'Chest Fly (Dumbbell)', primaryMuscle: MuscleGroup.chest, secondaryMuscles: [MuscleGroup.shoulders], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_cable_chest_fly'), name: 'Cable Chest Fly', primaryMuscle: MuscleGroup.chest, secondaryMuscles: [MuscleGroup.shoulders], equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_pec_deck'), name: 'Pec Deck Fly (Machine)', primaryMuscle: MuscleGroup.chest, equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_chest_press_machine'), name: 'Chest Press (Machine)', primaryMuscle: MuscleGroup.chest, secondaryMuscles: [MuscleGroup.triceps], equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_push_up'), name: 'Push-Up', primaryMuscle: MuscleGroup.chest, secondaryMuscles: [MuscleGroup.triceps, MuscleGroup.core], equipment: EquipmentType.bodyweight, category: ExerciseCategory.bodyweightReps),
    ExerciseEntity(id: ExerciseId('ex_incline_push_up'), name: 'Incline Push-Up', primaryMuscle: MuscleGroup.chest, secondaryMuscles: [MuscleGroup.triceps], equipment: EquipmentType.bodyweight, category: ExerciseCategory.bodyweightReps),

    // Back
    ExerciseEntity(id: ExerciseId('ex_deadlift'), name: 'Deadlift (Barbell)', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.hamstrings, MuscleGroup.glutes, MuscleGroup.forearms], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps, instructions: 'Keep bar close over midfoot, neutral spine, brace hard, and stand tall to lockout.'),
    ExerciseEntity(id: ExerciseId('ex_pull_up'), name: 'Pull-Up', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.biceps, MuscleGroup.forearms], equipment: EquipmentType.bodyweight, category: ExerciseCategory.bodyweightReps),
    ExerciseEntity(id: ExerciseId('ex_chin_up'), name: 'Chin-Up', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.biceps], equipment: EquipmentType.bodyweight, category: ExerciseCategory.bodyweightReps),
    ExerciseEntity(id: ExerciseId('ex_assisted_pull_up'), name: 'Assisted Pull-Up (Machine)', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.biceps], equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_lat_pulldown'), name: 'Lat Pulldown (Cable)', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.biceps], equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_close_grip_pulldown'), name: 'Close-Grip Lat Pulldown', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.biceps], equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_barbell_row'), name: 'Bent Over Row (Barbell)', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.biceps, MuscleGroup.core], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_pendlay_row'), name: 'Pendlay Row (Barbell)', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.biceps], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_one_arm_db_row'), name: 'Single-Arm Row (Dumbbell)', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.biceps], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_chest_supported_row'), name: 'Chest-Supported Row (Machine)', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.biceps], equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_seated_cable_row'), name: 'Seated Cable Row', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.biceps], equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_straight_arm_pulldown'), name: 'Straight-Arm Pulldown (Cable)', primaryMuscle: MuscleGroup.back, equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_t_bar_row'), name: 'T-Bar Row', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.biceps], equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_shrug_db'), name: 'Shrug (Dumbbell)', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.forearms], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_back_extension'), name: 'Back Extension', primaryMuscle: MuscleGroup.back, secondaryMuscles: [MuscleGroup.glutes, MuscleGroup.hamstrings], equipment: EquipmentType.bodyweight, category: ExerciseCategory.bodyweightReps),

    // Shoulders
    ExerciseEntity(id: ExerciseId('ex_overhead_press'), name: 'Overhead Press (Barbell)', primaryMuscle: MuscleGroup.shoulders, secondaryMuscles: [MuscleGroup.triceps, MuscleGroup.core], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_seated_db_press'), name: 'Shoulder Press (Dumbbell)', primaryMuscle: MuscleGroup.shoulders, secondaryMuscles: [MuscleGroup.triceps], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_arnold_press'), name: 'Arnold Press (Dumbbell)', primaryMuscle: MuscleGroup.shoulders, secondaryMuscles: [MuscleGroup.triceps], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_machine_shoulder_press'), name: 'Shoulder Press (Machine)', primaryMuscle: MuscleGroup.shoulders, secondaryMuscles: [MuscleGroup.triceps], equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_lateral_raise'), name: 'Lateral Raise (Dumbbell)', primaryMuscle: MuscleGroup.shoulders, equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_cable_lateral_raise'), name: 'Lateral Raise (Cable)', primaryMuscle: MuscleGroup.shoulders, equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_front_raise'), name: 'Front Raise (Dumbbell)', primaryMuscle: MuscleGroup.shoulders, equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_rear_delt_fly'), name: 'Rear Delt Fly (Dumbbell)', primaryMuscle: MuscleGroup.shoulders, secondaryMuscles: [MuscleGroup.back], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_reverse_pec_deck'), name: 'Reverse Pec Deck (Machine)', primaryMuscle: MuscleGroup.shoulders, secondaryMuscles: [MuscleGroup.back], equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_face_pull'), name: 'Face Pull (Cable)', primaryMuscle: MuscleGroup.shoulders, secondaryMuscles: [MuscleGroup.back], equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_upright_row'), name: 'Upright Row (Cable)', primaryMuscle: MuscleGroup.shoulders, secondaryMuscles: [MuscleGroup.biceps], equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_band_pull_apart'), name: 'Band Pull-Apart', primaryMuscle: MuscleGroup.shoulders, secondaryMuscles: [MuscleGroup.back], equipment: EquipmentType.resistanceBand, category: ExerciseCategory.weightedReps),

    // Biceps & Forearms
    ExerciseEntity(id: ExerciseId('ex_barbell_curl'), name: 'Bicep Curl (Barbell)', primaryMuscle: MuscleGroup.biceps, secondaryMuscles: [MuscleGroup.forearms], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_ez_bar_curl'), name: 'EZ-Bar Curl', primaryMuscle: MuscleGroup.biceps, secondaryMuscles: [MuscleGroup.forearms], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_db_curl'), name: 'Bicep Curl (Dumbbell)', primaryMuscle: MuscleGroup.biceps, equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_incline_db_curl'), name: 'Incline Curl (Dumbbell)', primaryMuscle: MuscleGroup.biceps, equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_hammer_curl'), name: 'Hammer Curl (Dumbbell)', primaryMuscle: MuscleGroup.biceps, secondaryMuscles: [MuscleGroup.forearms], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_preacher_curl'), name: 'Preacher Curl (Machine)', primaryMuscle: MuscleGroup.biceps, equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_cable_curl'), name: 'Bicep Curl (Cable)', primaryMuscle: MuscleGroup.biceps, equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_wrist_curl'), name: 'Wrist Curl (Dumbbell)', primaryMuscle: MuscleGroup.forearms, equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_farmers_walk'), name: 'Farmers Walk', primaryMuscle: MuscleGroup.forearms, secondaryMuscles: [MuscleGroup.core, MuscleGroup.back], equipment: EquipmentType.dumbbell, category: ExerciseCategory.distanceDuration),

    // Triceps
    ExerciseEntity(id: ExerciseId('ex_tricep_pushdown'), name: 'Tricep Pushdown (Cable)', primaryMuscle: MuscleGroup.triceps, equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_rope_pushdown'), name: 'Rope Pushdown (Cable)', primaryMuscle: MuscleGroup.triceps, equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_overhead_tricep_ext'), name: 'Overhead Tricep Extension (Cable)', primaryMuscle: MuscleGroup.triceps, equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_skullcrusher'), name: 'Skullcrusher (Barbell)', primaryMuscle: MuscleGroup.triceps, equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_close_grip_bench'), name: 'Close-Grip Bench Press', primaryMuscle: MuscleGroup.triceps, secondaryMuscles: [MuscleGroup.chest, MuscleGroup.shoulders], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_dip'), name: 'Chest / Tricep Dip', primaryMuscle: MuscleGroup.triceps, secondaryMuscles: [MuscleGroup.chest, MuscleGroup.shoulders], equipment: EquipmentType.bodyweight, category: ExerciseCategory.bodyweightReps),
    ExerciseEntity(id: ExerciseId('ex_db_tricep_kickback'), name: 'Tricep Kickback (Dumbbell)', primaryMuscle: MuscleGroup.triceps, equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),

    // Quadriceps
    ExerciseEntity(id: ExerciseId('ex_back_squat'), name: 'Squat (Barbell)', primaryMuscle: MuscleGroup.quadriceps, secondaryMuscles: [MuscleGroup.glutes, MuscleGroup.hamstrings, MuscleGroup.core], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_front_squat'), name: 'Front Squat (Barbell)', primaryMuscle: MuscleGroup.quadriceps, secondaryMuscles: [MuscleGroup.glutes, MuscleGroup.core], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_goblet_squat'), name: 'Goblet Squat (Dumbbell)', primaryMuscle: MuscleGroup.quadriceps, secondaryMuscles: [MuscleGroup.glutes], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_hack_squat'), name: 'Hack Squat (Machine)', primaryMuscle: MuscleGroup.quadriceps, secondaryMuscles: [MuscleGroup.glutes], equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_leg_press'), name: 'Leg Press (Machine)', primaryMuscle: MuscleGroup.quadriceps, secondaryMuscles: [MuscleGroup.glutes, MuscleGroup.hamstrings], equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_bulgarian_split_squat'), name: 'Bulgarian Split Squat', primaryMuscle: MuscleGroup.quadriceps, secondaryMuscles: [MuscleGroup.glutes, MuscleGroup.hamstrings], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_walking_lunge'), name: 'Walking Lunge (Dumbbell)', primaryMuscle: MuscleGroup.quadriceps, secondaryMuscles: [MuscleGroup.glutes], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_leg_extension'), name: 'Leg Extension (Machine)', primaryMuscle: MuscleGroup.quadriceps, equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_step_up'), name: 'Step-Up (Dumbbell)', primaryMuscle: MuscleGroup.quadriceps, secondaryMuscles: [MuscleGroup.glutes], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),

    // Hamstrings & Glutes & Calves
    ExerciseEntity(id: ExerciseId('ex_rdl'), name: 'Romanian Deadlift (Barbell)', primaryMuscle: MuscleGroup.hamstrings, secondaryMuscles: [MuscleGroup.glutes, MuscleGroup.back], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_db_rdl'), name: 'Romanian Deadlift (Dumbbell)', primaryMuscle: MuscleGroup.hamstrings, secondaryMuscles: [MuscleGroup.glutes], equipment: EquipmentType.dumbbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_leg_curl'), name: 'Lying Leg Curl (Machine)', primaryMuscle: MuscleGroup.hamstrings, equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_seated_leg_curl'), name: 'Seated Leg Curl (Machine)', primaryMuscle: MuscleGroup.hamstrings, equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_good_morning'), name: 'Good Morning (Barbell)', primaryMuscle: MuscleGroup.hamstrings, secondaryMuscles: [MuscleGroup.back, MuscleGroup.glutes], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_hip_thrust'), name: 'Hip Thrust (Barbell)', primaryMuscle: MuscleGroup.glutes, secondaryMuscles: [MuscleGroup.hamstrings], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_glute_bridge'), name: 'Glute Bridge (Bodyweight)', primaryMuscle: MuscleGroup.glutes, equipment: EquipmentType.bodyweight, category: ExerciseCategory.bodyweightReps),
    ExerciseEntity(id: ExerciseId('ex_cable_kickback'), name: 'Glute Kickback (Cable)', primaryMuscle: MuscleGroup.glutes, equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_hip_abduction'), name: 'Hip Abduction (Machine)', primaryMuscle: MuscleGroup.glutes, equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_standing_calf_raise'), name: 'Standing Calf Raise', primaryMuscle: MuscleGroup.calves, equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_seated_calf_raise'), name: 'Seated Calf Raise', primaryMuscle: MuscleGroup.calves, equipment: EquipmentType.machine, category: ExerciseCategory.weightedReps),

    // Core
    ExerciseEntity(id: ExerciseId('ex_plank'), name: 'Plank', primaryMuscle: MuscleGroup.core, equipment: EquipmentType.bodyweight, category: ExerciseCategory.duration),
    ExerciseEntity(id: ExerciseId('ex_side_plank'), name: 'Side Plank', primaryMuscle: MuscleGroup.core, equipment: EquipmentType.bodyweight, category: ExerciseCategory.duration),
    ExerciseEntity(id: ExerciseId('ex_hanging_leg_raise'), name: 'Hanging Leg Raise', primaryMuscle: MuscleGroup.core, secondaryMuscles: [MuscleGroup.forearms], equipment: EquipmentType.bodyweight, category: ExerciseCategory.bodyweightReps),
    ExerciseEntity(id: ExerciseId('ex_cable_crunch'), name: 'Cable Crunch', primaryMuscle: MuscleGroup.core, equipment: EquipmentType.cable, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_ab_wheel'), name: 'Ab Wheel Rollout', primaryMuscle: MuscleGroup.core, equipment: EquipmentType.other, category: ExerciseCategory.bodyweightReps),
    ExerciseEntity(id: ExerciseId('ex_russian_twist'), name: 'Russian Twist', primaryMuscle: MuscleGroup.core, equipment: EquipmentType.other, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_dead_bug'), name: 'Dead Bug', primaryMuscle: MuscleGroup.core, equipment: EquipmentType.bodyweight, category: ExerciseCategory.bodyweightReps),

    // Full Body & Cardio
    ExerciseEntity(id: ExerciseId('ex_kb_swing'), name: 'Kettlebell Swing', primaryMuscle: MuscleGroup.fullBody, secondaryMuscles: [MuscleGroup.glutes, MuscleGroup.hamstrings, MuscleGroup.core], equipment: EquipmentType.kettlebell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_burpee'), name: 'Burpee', primaryMuscle: MuscleGroup.fullBody, equipment: EquipmentType.bodyweight, category: ExerciseCategory.bodyweightReps),
    ExerciseEntity(id: ExerciseId('ex_clean_and_press'), name: 'Clean & Press (Barbell)', primaryMuscle: MuscleGroup.fullBody, secondaryMuscles: [MuscleGroup.shoulders, MuscleGroup.glutes], equipment: EquipmentType.barbell, category: ExerciseCategory.weightedReps),
    ExerciseEntity(id: ExerciseId('ex_treadmill_run'), name: 'Treadmill Run', primaryMuscle: MuscleGroup.cardio, equipment: EquipmentType.machine, category: ExerciseCategory.distanceDuration),
    ExerciseEntity(id: ExerciseId('ex_rowing_machine'), name: 'Rowing Machine', primaryMuscle: MuscleGroup.cardio, secondaryMuscles: [MuscleGroup.back], equipment: EquipmentType.machine, category: ExerciseCategory.distanceDuration),
    ExerciseEntity(id: ExerciseId('ex_stationary_bike'), name: 'Stationary Bike', primaryMuscle: MuscleGroup.cardio, equipment: EquipmentType.machine, category: ExerciseCategory.distanceDuration),
    ExerciseEntity(id: ExerciseId('ex_jump_rope'), name: 'Jump Rope', primaryMuscle: MuscleGroup.cardio, secondaryMuscles: [MuscleGroup.calves], equipment: EquipmentType.other, category: ExerciseCategory.duration),
    ExerciseEntity(id: ExerciseId('ex_stair_climber'), name: 'Stair Climber', primaryMuscle: MuscleGroup.cardio, secondaryMuscles: [MuscleGroup.glutes, MuscleGroup.quadriceps], equipment: EquipmentType.machine, category: ExerciseCategory.duration),
  ];
}

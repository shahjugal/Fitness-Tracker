import 'package:flutter/foundation.dart';

/// Centralized ValueKeys and Semantics identifiers shared across app widgets,
/// Dart integration tests (`integration_test`, `patrol_test`), and Maestro/Playwright.
abstract final class TestKeys {
  // Navigation tabs
  static const String navWorkoutId = 'nav_workout';
  static const String navHistoryId = 'nav_history';
  static const String navExercisesId = 'nav_exercises';
  static const String navBodyId = 'nav_body';
  static const ValueKey<String> navWorkout = ValueKey(navWorkoutId);
  static const ValueKey<String> navHistory = ValueKey(navHistoryId);
  static const ValueKey<String> navExercises = ValueKey(navExercisesId);
  static const ValueKey<String> navBody = ValueKey(navBodyId);
  static const String settingsButtonId = 'btn_settings';
  static const ValueKey<String> settingsButton = ValueKey(settingsButtonId);

  // Workout Hub & Active Workout
  static const String startEmptyWorkoutId = 'btn_start_empty_workout';
  static const ValueKey<String> startEmptyWorkout = ValueKey(startEmptyWorkoutId);
  static const String resumeWorkoutId = 'btn_resume_workout';
  static const ValueKey<String> resumeWorkout = ValueKey(resumeWorkoutId);
  static const String createRoutineId = 'btn_create_routine';
  static const ValueKey<String> createRoutine = ValueKey(createRoutineId);
  static const String activeAddExerciseId = 'btn_active_add_exercise';
  static const ValueKey<String> activeAddExercise = ValueKey(activeAddExerciseId);
  static const String activeFinishWorkoutId = 'btn_active_finish_workout';
  static const ValueKey<String> activeFinishWorkout = ValueKey(activeFinishWorkoutId);
  static const String activeDiscardWorkoutId = 'btn_active_discard_workout';
  static const ValueKey<String> activeDiscardWorkout = ValueKey(activeDiscardWorkoutId);
  static const String activeUndoId = 'btn_active_undo';
  static const ValueKey<String> activeUndo = ValueKey(activeUndoId);
  static const String activeRedoId = 'btn_active_redo';
  static const ValueKey<String> activeRedo = ValueKey(activeRedoId);
  static const String restTimerBannerId = 'rest_timer_banner';
  static const ValueKey<String> restTimerBanner = ValueKey(restTimerBannerId);

  // Exercises
  static const String exerciseSearchFieldId = 'input_exercise_search';
  static const ValueKey<String> exerciseSearchField = ValueKey(exerciseSearchFieldId);
  static const String createExerciseId = 'btn_create_exercise';
  static const ValueKey<String> createExercise = ValueKey(createExerciseId);

  // Body measurements
  static const String addMeasurementId = 'btn_add_measurement';
  static const ValueKey<String> addMeasurement = ValueKey(addMeasurementId);
  static const String measurementWeightFieldId = 'input_measurement_weight';
  static const ValueKey<String> measurementWeightField = ValueKey(measurementWeightFieldId);
  static const String saveMeasurementId = 'btn_save_measurement';
  static const ValueKey<String> saveMeasurement = ValueKey(saveMeasurementId);

  // Settings
  static const String themeModeSegmentedId = 'seg_theme_mode';
  static const ValueKey<String> themeModeSegmented = ValueKey(themeModeSegmentedId);
  static const String weightUnitSegmentedId = 'seg_weight_unit';
  static const ValueKey<String> weightUnitSegmented = ValueKey(weightUnitSegmentedId);
  static const String exportWorkoutsCsvId = 'btn_export_workouts_csv';
  static const ValueKey<String> exportWorkoutsCsv = ValueKey(exportWorkoutsCsvId);
  static const String exportMeasurementsCsvId = 'btn_export_measurements_csv';
  static const ValueKey<String> exportMeasurementsCsv = ValueKey(exportMeasurementsCsvId);
  static const String accountButtonId = 'btn_account';
  static const ValueKey<String> accountButton = ValueKey(accountButtonId);
  static const String accountEmailFieldId = 'input_account_email';
  static const ValueKey<String> accountEmailField = ValueKey(accountEmailFieldId);
  static const String accountPasswordFieldId = 'input_account_password';
  static const ValueKey<String> accountPasswordField = ValueKey(accountPasswordFieldId);
  static const String accountNameFieldId = 'input_account_name';
  static const ValueKey<String> accountNameField = ValueKey(accountNameFieldId);
  static const String accountSubmitId = 'btn_account_submit';
  static const ValueKey<String> accountSubmit = ValueKey(accountSubmitId);
  static const String accountGuestId = 'btn_account_guest';
  static const ValueKey<String> accountGuest = ValueKey(accountGuestId);
  static const String accountSignOutId = 'btn_account_sign_out';
  static const ValueKey<String> accountSignOut = ValueKey(accountSignOutId);
  static const String accountSyncNowId = 'btn_account_sync_now';
  static const ValueKey<String> accountSyncNow = ValueKey(accountSyncNowId);
  static const String accountDeleteId = 'btn_account_delete';
  static const ValueKey<String> accountDelete = ValueKey(accountDeleteId);

  static String routineStartId(String id) => 'btn_start_routine_$id';
  static ValueKey<String> routineStart(String id) => ValueKey(routineStartId(id));
  static String exerciseItemId(String id) => 'item_exercise_$id';
  static ValueKey<String> exerciseItem(String id) => ValueKey(exerciseItemId(id));
  static String setCompleteId(String setId) => 'btn_complete_set_$setId';
  static ValueKey<String> setComplete(String setId) => ValueKey(setCompleteId(setId));
  static String addSetId(String workoutExerciseId) => 'btn_add_set_$workoutExerciseId';
  static ValueKey<String> addSet(String workoutExerciseId) =>
      ValueKey(addSetId(workoutExerciseId));
  static String historyItemId(String workoutId) => 'item_history_$workoutId';
  static ValueKey<String> historyItem(String workoutId) =>
      ValueKey(historyItemId(workoutId));
}

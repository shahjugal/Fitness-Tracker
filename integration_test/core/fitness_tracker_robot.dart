import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:flutter_test/flutter_test.dart';

import 'base_robot.dart';

class FitnessTrackerRobot extends BaseRobot {
  const FitnessTrackerRobot(super.tester);

  Future<void> expectOnWorkoutHub() =>
      pumpUntilFound(find.byKey(TestKeys.startEmptyWorkout));

  Future<void> expectOnHistoryTab() =>
      pumpUntilFound(find.text('Weekly Volume (8 Weeks)'));

  Future<void> expectOnExercisesTab() =>
      pumpUntilFound(find.byKey(TestKeys.exerciseSearchField));

  Future<void> expectOnBodyTab() =>
      pumpUntilFound(find.byKey(TestKeys.addMeasurement));

  Future<void> startPushDayRoutine() =>
      tapWhenVisible(find.byKey(TestKeys.routineStart('routine_push')));

  Future<void> finishActiveWorkout() =>
      tapWhenVisible(find.byKey(TestKeys.activeFinishWorkout));

  Future<void> openWorkoutTab() async {
    await tapWhenVisible(find.byKey(TestKeys.navWorkout));
    await expectOnWorkoutHub();
  }

  Future<void> openHistoryTab() async {
    await tapWhenVisible(find.byKey(TestKeys.navHistory));
    await expectOnHistoryTab();
  }

  Future<void> openExercisesTab() async {
    await tapWhenVisible(find.byKey(TestKeys.navExercises));
    await expectOnExercisesTab();
  }

  Future<void> openBodyTab() async {
    await tapWhenVisible(find.byKey(TestKeys.navBody));
    await expectOnBodyTab();
  }

  Future<void> openSettings() =>
      tapWhenVisible(find.byKey(TestKeys.settingsButton));

  Future<void> searchExercises(String query) async {
    final field = find.byKey(TestKeys.exerciseSearchField);
    await pumpUntilFound(field);
    await tester.enterText(field, query);
    await tester.pump(const Duration(milliseconds: 200));
  }

  Future<void> logBodyWeight(String weight) async {
    await tapWhenVisible(find.byKey(TestKeys.addMeasurement));
    final input = find.byKey(TestKeys.measurementWeightField);
    await pumpUntilFound(input);
    await tester.enterText(input, weight);
    await tapWhenVisible(find.byKey(TestKeys.saveMeasurement));
  }
}

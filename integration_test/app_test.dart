import 'package:fitness_tracker/main_mock.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'core/fitness_tracker_robot.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('smoke: start routine, finish workout, browse tabs, log weight', (
    tester,
  ) async {
    await app.main();
    final robot = FitnessTrackerRobot(tester);

    await robot.expectOnWorkoutHub();
    await robot.startPushDayRoutine();
    await robot.finishActiveWorkout();
    await robot.expectOnWorkoutHub();

    await robot.openHistoryTab();
    await robot.openExercisesTab();
    await robot.searchExercises('Bench');
    await robot.openBodyTab();
    await robot.logBodyWeight('76.2');
  }, tags: const ['smoke']);
}

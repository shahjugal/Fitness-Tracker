import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:fitness_tracker/main_mock.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

/// Option D native-boundary E2E scaffold (Patrol 4.x).
/// Run via: `patrol test -t patrol_test/app_test.dart`
void main() {
  patrolTest(
    'starts Push Day routine and completes flow without native crash',
    ($) async {
      await app.main();
      await $.pump(const Duration(seconds: 1));
      await $(TestKeys.routineStart('routine_push')).tap();
      await $(TestKeys.activeFinishWorkout).tap();
      await $(TestKeys.navHistory).tap();
      expect($(TestKeys.navHistory), findsOneWidget);
    },
  );
}

import 'package:flutter_test/flutter_test.dart';

/// Base Robot enforcing bounded waits instead of raw `pumpAndSettle()`.
abstract class BaseRobot {
  const BaseRobot(this.tester);

  final WidgetTester tester;

  Future<void> pumpUntilFound(
    Finder finder, {
    Duration timeout = const Duration(seconds: 10),
    Duration step = const Duration(milliseconds: 100),
  }) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(step);
      if (finder.evaluate().isNotEmpty) return;
    }
    throw TestFailure('Timed out waiting for finder: $finder');
  }

  Future<void> tapWhenVisible(Finder finder) async {
    await pumpUntilFound(finder);
    await tester.tap(finder.first);
    await tester.pump(const Duration(milliseconds: 250));
  }
}

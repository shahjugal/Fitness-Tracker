import 'package:fitness_tracker/core/commands/command.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:flutter_test/flutter_test.dart';

class _CounterCommand implements UndoableCommand {
  _CounterCommand({
    required this.counter,
    required this.delta,
    this.shouldFail = false,
  });

  final List<int> counter;
  final int delta;
  final bool shouldFail;

  @override
  String get label => 'Add $delta';

  @override
  ResultVoid execute() async {
    if (shouldFail) return const Result.failure(UnexpectedFailure());
    counter[0] += delta;
    return const Result.success(null);
  }

  @override
  ResultVoid undo() async {
    counter[0] -= delta;
    return const Result.success(null);
  }
}

void main() {
  test('execute, undo, and redo mutate state cleanly', () async {
    final value = [0];
    final history = CommandHistory();

    expect((await history.execute(_CounterCommand(counter: value, delta: 5))).isSuccess, isTrue);
    expect(value[0], 5);
    expect(history.canUndo, isTrue);
    expect(history.canRedo, isFalse);

    expect((await history.undo()).isSuccess, isTrue);
    expect(value[0], 0);
    expect(history.canUndo, isFalse);
    expect(history.canRedo, isTrue);

    expect((await history.redo()).isSuccess, isTrue);
    expect(value[0], 5);
  });

  test('failed execute does not push onto undo stack', () async {
    final value = [10];
    final history = CommandHistory();

    final res = await history.execute(
      _CounterCommand(counter: value, delta: 3, shouldFail: true),
    );
    expect(res.isFailure, isTrue);
    expect(history.canUndo, isFalse);
    expect(value[0], 10);
  });

  test('bounded stack drops oldest entries past maxSize', () async {
    final value = [0];
    final history = CommandHistory(maxSize: 2);

    await history.execute(_CounterCommand(counter: value, delta: 1));
    await history.execute(_CounterCommand(counter: value, delta: 2));
    await history.execute(_CounterCommand(counter: value, delta: 3));
    expect(value[0], 6);

    await history.undo();
    await history.undo();
    expect(value[0], 1);
    expect(history.canUndo, isFalse);
  });
}

import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';

abstract interface class Command {
  String get label;
  ResultVoid execute();
}

abstract interface class UndoableCommand implements Command {
  ResultVoid undo();
}

class CommandHistory {
  CommandHistory({this.maxSize = 50});

  final int maxSize;
  final List<UndoableCommand> _undoStack = [];
  final List<UndoableCommand> _redoStack = [];
  bool _isBusy = false;

  bool get canUndo => _undoStack.isNotEmpty && !_isBusy;
  bool get canRedo => _redoStack.isNotEmpty && !_isBusy;
  bool get isBusy => _isBusy;
  String? get lastUndoLabel => _undoStack.isEmpty ? null : _undoStack.last.label;
  String? get lastRedoLabel => _redoStack.isEmpty ? null : _redoStack.last.label;

  ResultVoid execute(UndoableCommand command) async {
    if (_isBusy) return const Result.success(null);
    _isBusy = true;
    try {
      final result = await command.execute();
      if (result.isSuccess) {
        _undoStack.add(command);
        if (_undoStack.length > maxSize) _undoStack.removeAt(0);
        _redoStack.clear();
      }
      return result;
    } finally {
      _isBusy = false;
    }
  }

  ResultVoid undo() async {
    if (!canUndo) return const Result.success(null);
    _isBusy = true;
    try {
      final command = _undoStack.last;
      final result = await command.undo();
      if (result.isSuccess) {
        _undoStack.removeLast();
        _redoStack.add(command);
      }
      return result;
    } finally {
      _isBusy = false;
    }
  }

  ResultVoid redo() async {
    if (!canRedo) return const Result.success(null);
    _isBusy = true;
    try {
      final command = _redoStack.last;
      final result = await command.execute();
      if (result.isSuccess) {
        _redoStack.removeLast();
        _undoStack.add(command);
      }
      return result;
    } finally {
      _isBusy = false;
    }
  }

  void clear() {
    _undoStack.clear();
    _redoStack.clear();
  }
}

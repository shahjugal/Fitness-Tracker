import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/presentation/bloc/exercises_bloc.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/routines/presentation/bloc/routines_bloc.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

class RoutineBuilderPage extends StatefulWidget {
  const RoutineBuilderPage({this.routineId, super.key});

  final String? routineId;

  @override
  State<RoutineBuilderPage> createState() => _RoutineBuilderPageState();
}

class _RoutineBuilderPageState extends State<RoutineBuilderPage> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  final List<RoutineExerciseEntity> _exercises = [];
  RoutineFolderId? _folderId;
  DateTime _createdAt = DateTime.now().toUtc();
  bool _initialized = false;
  final _uuid = const Uuid();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final id = widget.routineId;
    if (id != null && id != 'new') {
      final routines = context.read<RoutinesBloc>().state.routines;
      for (final r in routines) {
        if (r.id.value == id) {
          _nameController.text = r.name;
          _notesController.text = r.notes;
          _folderId = r.folderId;
          _createdAt = r.createdAt;
          _exercises.addAll(r.exercises);
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addExercise() async {
    final exercises = context.read<ExercisesBloc>().state.allExercises;
    final selected = await showModalBottomSheet<ExerciseEntity>(
      context: context,
      builder: (sheetContext) => ListView.builder(
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          final ex = exercises[index];
          return ListTile(
            title: Text(ex.name),
            subtitle: Text(ex.primaryMuscle.displayName),
            onTap: () => Navigator.of(sheetContext).pop(ex),
          );
        },
      ),
    );
    if (selected != null && mounted) {
      setState(() {
        _exercises.add(
          RoutineExerciseEntity(
            id: RoutineExerciseId('re_${_uuid.v4()}'),
            exerciseId: selected.id,
            exerciseName: selected.name,
            sortOrder: _exercises.length,
          ),
        );
      });
    }
  }

  Future<void> _editTargets(int index) async {
    final ex = _exercises[index];
    final setsCtrl = TextEditingController(text: '${ex.targetSets}');
    final minCtrl = TextEditingController(text: '${ex.targetMinReps}');
    final maxCtrl = TextEditingController(text: '${ex.targetMaxReps}');
    final restCtrl = TextEditingController(text: '${ex.restSeconds}');
    final updated = await showDialog<RoutineExerciseEntity>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ex.exerciseName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: setsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target sets'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: minCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Min reps'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: maxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Max reps'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: restCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Rest (seconds)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(
              ex.copyWith(
                targetSets:
                    (int.tryParse(setsCtrl.text) ?? ex.targetSets).clamp(1, 20),
                targetMinReps:
                    (int.tryParse(minCtrl.text) ?? ex.targetMinReps).clamp(1, 100),
                targetMaxReps:
                    (int.tryParse(maxCtrl.text) ?? ex.targetMaxReps).clamp(1, 100),
                restSeconds:
                    (int.tryParse(restCtrl.text) ?? ex.restSeconds).clamp(15, 600),
              ),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    setsCtrl.dispose();
    minCtrl.dispose();
    maxCtrl.dispose();
    restCtrl.dispose();
    if (updated != null && mounted) {
      setState(() => _exercises[index] = updated);
    }
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final id = widget.routineId != null && widget.routineId != 'new'
        ? RoutineId(widget.routineId ?? '')
        : RoutineId('routine_${_uuid.v4()}');
    final routine = RoutineEntity(
      id: id,
      name: name,
      folderId: _folderId,
      notes: _notesController.text.trim(),
      createdAt: _createdAt,
      updatedAt: DateTime.now().toUtc(),
      exercises: [
        for (var i = 0; i < _exercises.length; i++)
          _exercises[i].copyWith(sortOrder: i),
      ],
    );
    context.read<RoutinesBloc>().add(RoutinesEvent.saved(routine));
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final folders = context.watch<RoutinesBloc>().state.folders;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.routineBuilderTitle),
        actions: [
          FilledButton(
            onPressed: _save,
            child: Text(l10n.save),
          ),
          SizedBox(width: spacing.sm),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(spacing.md),
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: l10n.routineNameLabel),
          ),
          SizedBox(height: spacing.sm + 4),
          if (folders.isNotEmpty) ...[
            DropdownButtonFormField<String?>(
              initialValue: _folderId?.value,
              decoration: const InputDecoration(labelText: 'Folder'),
              items: [
                const DropdownMenuItem<String?>(
                  child: Text('No Folder'),
                ),
                for (final f in folders)
                  DropdownMenuItem<String?>(
                    value: f.id.value,
                    child: Text(f.name),
                  ),
              ],
              onChanged: (v) => setState(
                () => _folderId = v == null ? null : RoutineFolderId(v),
              ),
            ),
            SizedBox(height: spacing.sm + 4),
          ],
          TextField(
            controller: _notesController,
            maxLines: 2,
            decoration: InputDecoration(labelText: l10n.notesLabel),
          ),
          SizedBox(height: spacing.md),
          for (var i = 0; i < _exercises.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: spacing.sm),
              child: Card(
                child: ListTile(
                  onTap: () => _editTargets(i),
                  title: Text(_exercises[i].exerciseName),
                  subtitle: Text(
                    '${_exercises[i].targetSets} sets · '
                    '${_exercises[i].targetMinReps}-${_exercises[i].targetMaxReps} reps · '
                    '${_exercises[i].restSeconds}s rest',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (i > 0)
                        IconButton(
                          tooltip: 'Move up',
                          icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                          onPressed: () => setState(() {
                            final item = _exercises.removeAt(i);
                            _exercises.insert(i - 1, item);
                          }),
                        ),
                      if (i + 1 < _exercises.length)
                        IconButton(
                          tooltip: 'Move down',
                          icon:
                              const Icon(Icons.arrow_downward_rounded, size: 18),
                          onPressed: () => setState(() {
                            final item = _exercises.removeAt(i);
                            _exercises.insert(i + 1, item);
                          }),
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                        onPressed: () => setState(() => _exercises.removeAt(i)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SizedBox(height: spacing.sm),
          FilledButton.tonalIcon(
            onPressed: _addExercise,
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.addExercise),
          ),
        ],
      ),
    );
  }
}

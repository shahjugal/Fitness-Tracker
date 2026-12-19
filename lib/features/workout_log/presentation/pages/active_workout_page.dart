import 'dart:async';

import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:fitness_tracker/core/experiments/experiment_service.dart';
import 'package:fitness_tracker/core/widgets/app_empty_state.dart';
import 'package:fitness_tracker/core/widgets/app_loading_indicator.dart';
import 'package:fitness_tracker/core/widgets/semantic_box.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/presentation/bloc/exercises_bloc.dart';
import 'package:fitness_tracker/features/history/presentation/bloc/history_bloc.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/gym_calculators.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/workout_stats_calculator.dart';
import 'package:fitness_tracker/features/workout_log/presentation/bloc/active_workout_bloc.dart';
import 'package:fitness_tracker/features/workout_log/presentation/bloc/rest_timer_cubit.dart';
import 'package:fitness_tracker/features/workout_log/presentation/widgets/calculators_sheet.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ActiveWorkoutPage extends StatefulWidget {
  const ActiveWorkoutPage({
    required this.experimentService,
    super.key,
  });

  final ExperimentService experimentService;

  @override
  State<ActiveWorkoutPage> createState() => _ActiveWorkoutPageState();
}

class _ActiveWorkoutPageState extends State<ActiveWorkoutPage> {
  Timer? _clockTimer;
  DateTime _now = DateTime.now().toUtc();

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now().toUtc());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  Future<void> _pickExercise(BuildContext context) async {
    final picked = await showModalBottomSheet<ExerciseEntity>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _ExercisePickerSheet(),
    );
    if (picked != null && context.mounted) {
      context
          .read<ActiveWorkoutBloc>()
          .add(ActiveWorkoutEvent.exerciseAdded(picked));
    }
  }

  Future<void> _editWorkoutNotes(BuildContext context, String currentNotes) async {
    final ctrl = TextEditingController(text: currentNotes);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Workout Notes'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Session notes...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (updated != null && context.mounted) {
      context
          .read<ActiveWorkoutBloc>()
          .add(ActiveWorkoutEvent.notesChanged(updated));
    }
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.discardWorkout),
        content: Text(l10n.discardWorkoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.discardWorkout),
          ),
        ],
      ),
    );
    if ((confirmed ?? false) && context.mounted) {
      context
          .read<ActiveWorkoutBloc>()
          .add(const ActiveWorkoutEvent.discardRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final prefs = context.watch<SettingsCubit>().state;
    final showRpe = widget.experimentService.isEnabled(
      'show_rpe_column',
      defaultValue: true,
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): () =>
            context
                .read<ActiveWorkoutBloc>()
                .add(const ActiveWorkoutEvent.undoRequested()),
        const SingleActivator(
          LogicalKeyboardKey.keyZ,
          control: true,
          shift: true,
        ): () =>
            context
                .read<ActiveWorkoutBloc>()
                .add(const ActiveWorkoutEvent.redoRequested()),
      },
      child: Focus(
        autofocus: true,
        child: BlocConsumer<ActiveWorkoutBloc, ActiveWorkoutState>(
          listenWhen: (prev, curr) =>
              prev.status != curr.status ||
              prev.triggerRestSeconds != curr.triggerRestSeconds,
          listener: (context, state) {
            if (state.status == ActiveWorkoutStatus.finished ||
                state.status == ActiveWorkoutStatus.discarded) {
              context.read<RestTimerCubit>().skip();
              if (context.canPop()) context.pop();
            } else if (state.triggerRestSeconds != null &&
                prefs.autoStartRestTimer) {
              context
                  .read<RestTimerCubit>()
                  .start(state.triggerRestSeconds ?? prefs.defaultRestSeconds);
            }
          },
          builder: (context, state) {
            final session = state.session;
            if (state.status == ActiveWorkoutStatus.loading) {
              return const Scaffold(body: AppLoadingIndicator());
            }
            if (session == null) {
              return Scaffold(
                appBar: AppBar(title: Text(l10n.activeWorkoutTitle)),
                body: AppEmptyState(
                  icon: Icons.fitness_center_rounded,
                  title: l10n.quickStartHeading,
                  message: l10n.noWorkoutsMessage,
                  action: FilledButton(
                    onPressed: () => context.read<ActiveWorkoutBloc>().add(
                          const ActiveWorkoutEvent.startEmptyRequested(),
                        ),
                    child: Text(l10n.startEmptyWorkout),
                  ),
                ),
              );
            }

            final volume = WorkoutStatsCalculator.totalVolumeKg(session);
            final completedSets =
                WorkoutStatsCalculator.completedSetCount(session);
            final duration =
                WorkoutStatsCalculator.sessionDuration(session, now: _now);

            return Scaffold(
              appBar: AppBar(
                title: Text(session.name),
                actions: [
                  IconButton(
                    tooltip: 'Workout Notes',
                    icon: const Icon(Icons.note_alt_outlined),
                    onPressed: () =>
                        unawaited(_editWorkoutNotes(context, session.notes)),
                  ),
                  IconButton(
                    tooltip: 'Calculators',
                    icon: const Icon(Icons.calculate_outlined),
                    onPressed: () => unawaited(
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        builder: (_) => CalculatorsSheet(unit: prefs.weightUnit),
                      ),
                    ),
                  ),
                  SemanticBox(
                    identifier: TestKeys.activeUndoId,
                    label: l10n.undo,
                    button: true,
                    child: IconButton(
                      key: TestKeys.activeUndo,
                      tooltip: l10n.undo,
                      icon: const Icon(Icons.undo_rounded),
                      onPressed: state.canUndo
                          ? () => context
                              .read<ActiveWorkoutBloc>()
                              .add(const ActiveWorkoutEvent.undoRequested())
                          : null,
                    ),
                  ),
                  SemanticBox(
                    identifier: TestKeys.activeRedoId,
                    label: l10n.redo,
                    button: true,
                    child: IconButton(
                      key: TestKeys.activeRedo,
                      tooltip: l10n.redo,
                      icon: const Icon(Icons.redo_rounded),
                      onPressed: state.canRedo
                          ? () => context
                              .read<ActiveWorkoutBloc>()
                              .add(const ActiveWorkoutEvent.redoRequested())
                          : null,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(right: spacing.sm),
                    child: SemanticBox(
                      identifier: TestKeys.activeFinishWorkoutId,
                      label: l10n.finishWorkout,
                      button: true,
                      child: FilledButton(
                        key: TestKeys.activeFinishWorkout,
                        onPressed: () => context
                            .read<ActiveWorkoutBloc>()
                            .add(const ActiveWorkoutEvent.finishRequested()),
                        child: Text(l10n.finishWorkout),
                      ),
                    ),
                  ),
                ],
              ),
              body: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: spacing.md,
                      vertical: spacing.sm + 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceElevated,
                      border: Border(
                        bottom: BorderSide(color: context.colors.border),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _MetricSummary(
                          label: l10n.durationLabel,
                          value: _formatDuration(duration),
                        ),
                        _MetricSummary(
                          label: l10n.volumeLabel,
                          value: prefs.weightUnit.format(volume, decimals: 0),
                        ),
                        _MetricSummary(
                          label: l10n.setsLabel,
                          value: '$completedSets',
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(spacing.md),
                      children: [
                        for (final exercise in session.exercises)
                          Padding(
                            padding: EdgeInsets.only(bottom: spacing.md),
                            child: _ActiveExerciseCard(
                              exercise: exercise,
                              previousSets:
                                  PreviousSetsLookup.latestSetsForExercise(
                                history: context.watch<HistoryBloc>().state.workouts,
                                exerciseId: exercise.exerciseId.value,
                              ),
                              personalRecord: context
                                  .watch<HistoryBloc>()
                                  .state
                                  .personalRecords[exercise.exerciseId],
                              unit: prefs.weightUnit,
                              showRpe: showRpe,
                            ),
                          ),
                        SemanticBox(
                          identifier: TestKeys.activeAddExerciseId,
                          label: l10n.addExercise,
                          button: true,
                          child: FilledButton.tonalIcon(
                            key: TestKeys.activeAddExercise,
                            onPressed: () => _pickExercise(context),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.addExercise),
                          ),
                        ),
                        SizedBox(height: spacing.sm),
                        SemanticBox(
                          identifier: TestKeys.activeDiscardWorkoutId,
                          label: l10n.discardWorkout,
                          button: true,
                          child: TextButton(
                            key: TestKeys.activeDiscardWorkout,
                            style: TextButton.styleFrom(
                              foregroundColor: context.colorScheme.error,
                            ),
                            onPressed: () => _confirmDiscard(context),
                            child: Text(l10n.discardWorkout),
                          ),
                        ),
                        SizedBox(height: spacing.xl),
                      ],
                    ),
                  ),
                  const _RestTimerBar(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MetricSummary extends StatelessWidget {
  const _MetricSummary({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ActiveExerciseCard extends StatelessWidget {
  const _ActiveExerciseCard({
    required this.exercise,
    required this.previousSets,
    required this.personalRecord,
    required this.unit,
    required this.showRpe,
  });

  final WorkoutExerciseEntity exercise;
  final List<WorkoutSetEntity> previousSets;
  final ExercisePersonalRecord? personalRecord;
  final WeightUnit unit;
  final bool showRpe;

  Future<void> _replaceExercise(BuildContext context) async {
    final picked = await showModalBottomSheet<ExerciseEntity>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _ExercisePickerSheet(),
    );
    if (picked != null && context.mounted) {
      context.read<ActiveWorkoutBloc>().add(
            ActiveWorkoutEvent.exerciseReplaced(
              workoutExerciseId: exercise.id,
              newExercise: picked,
            ),
          );
    }
  }

  Future<void> _editNotes(BuildContext context) async {
    final ctrl = TextEditingController(text: exercise.notes);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${exercise.exerciseName} Notes'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Add cue or note...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (updated != null && context.mounted) {
      context.read<ActiveWorkoutBloc>().add(
            ActiveWorkoutEvent.exerciseNotesChanged(
              workoutExerciseId: exercise.id,
              notes: updated,
            ),
          );
    }
  }

  Future<void> _openCalculators(BuildContext context) async {
    final workingWeight =
        exercise.sets.isEmpty ? null : exercise.sets.last.weightKg;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CalculatorsSheet(
        unit: unit,
        initialWeightKg: workingWeight,
        onInsertWarmUpsKg: (sets) => context.read<ActiveWorkoutBloc>().add(
              ActiveWorkoutEvent.warmUpSetsInserted(
                workoutExerciseId: exercise.id,
                setsKg: sets,
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final isSuperset = exercise.supersetId != null;

    return Card(
      child: Container(
        decoration: isSuperset
            ? BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: context.colorScheme.tertiary,
                    width: 4,
                  ),
                ),
              )
            : null,
        child: Padding(
          padding: EdgeInsets.all(spacing.sm + 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.exerciseName,
                          style: context.textTheme.titleMedium?.copyWith(
                            color: context.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (isSuperset)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              'Superset',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: context.colorScheme.tertiary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (action) {
                      switch (action) {
                        case 'superset':
                          context.read<ActiveWorkoutBloc>().add(
                                ActiveWorkoutEvent.supersetToggled(exercise.id),
                              );
                        case 'calc':
                          unawaited(_openCalculators(context));
                        case 'replace':
                          unawaited(_replaceExercise(context));
                        case 'notes':
                          unawaited(_editNotes(context));
                        case 'remove':
                          context.read<ActiveWorkoutBloc>().add(
                                ActiveWorkoutEvent.exerciseRemoved(exercise.id),
                              );
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'superset',
                        child: Text(
                          isSuperset ? 'Unlink Superset' : 'Link Superset',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'replace',
                        child: Text('Replace Exercise'),
                      ),
                      const PopupMenuItem(
                        value: 'calc',
                        child: Text('Plates / Warm-Up / 1RM'),
                      ),
                      const PopupMenuItem(
                        value: 'notes',
                        child: Text('Exercise Notes'),
                      ),
                      PopupMenuItem(
                        value: 'remove',
                        child: Text(l10n.delete),
                      ),
                    ],
                  ),
                ],
              ),
              if (exercise.notes.isNotEmpty) ...[
                SizedBox(height: spacing.xs),
                Text(
                  exercise.notes,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ],
              SizedBox(height: spacing.xs),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 34,
                      child: Text(
                        l10n.setHeader,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 68,
                      child: Text(
                        'PREV',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colors.textMuted,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${l10n.weightHeader} (${unit.label})',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colors.textMuted,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l10n.repsHeader,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colors.textMuted,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (showRpe)
                      SizedBox(
                        width: 46,
                        child: Text(
                          l10n.rpeHeader,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.colors.textMuted,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(width: 42),
                  ],
                ),
              ),
              for (var i = 0; i < exercise.sets.length; i++)
                _WorkoutSetRow(
                  index: i + 1,
                  workoutExerciseId: exercise.id,
                  set: exercise.sets[i],
                  previousSet: i < previousSets.length ? previousSets[i] : null,
                  personalRecord: personalRecord,
                  unit: unit,
                  showRpe: showRpe,
                ),
              SizedBox(height: spacing.sm),
              SizedBox(
                width: double.infinity,
                child: SemanticBox(
                  identifier: TestKeys.addSetId(exercise.id.value),
                  label: l10n.addSet,
                  button: true,
                  child: OutlinedButton.icon(
                    key: TestKeys.addSet(exercise.id.value),
                    onPressed: () => context
                        .read<ActiveWorkoutBloc>()
                        .add(ActiveWorkoutEvent.setAdded(exercise.id)),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.addSet),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkoutSetRow extends StatelessWidget {
  const _WorkoutSetRow({
    required this.index,
    required this.workoutExerciseId,
    required this.set,
    required this.previousSet,
    required this.personalRecord,
    required this.unit,
    required this.showRpe,
  });

  final int index;
  final WorkoutExerciseId workoutExerciseId;
  final WorkoutSetEntity set;
  final WorkoutSetEntity? previousSet;
  final ExercisePersonalRecord? personalRecord;
  final WeightUnit unit;
  final bool showRpe;

  bool get _isPr {
    if (!set.isCompleted || set.setType == WorkoutSetType.warmup) return false;
    final pr = personalRecord;
    final w = set.weightKg ?? 0;
    final r = set.reps ?? 0;
    if (pr == null || w <= 0 || r <= 0) return false;
    final e1rm = WorkoutStatsCalculator.estimatedOneRepMaxKg(
      weightKg: w,
      reps: r,
    );
    return w > pr.maxWeightKg || e1rm > pr.estimatedOneRepMaxKg;
  }

  Color _typeColor(BuildContext context) => switch (set.setType) {
        WorkoutSetType.warmup => context.colors.setWarmup,
        WorkoutSetType.failure => context.colors.setFailure,
        WorkoutSetType.drop => context.colors.setDrop,
        WorkoutSetType.working => context.colorScheme.onSurface,
      };

  WorkoutSetType _nextType(WorkoutSetType current) => switch (current) {
        WorkoutSetType.working => WorkoutSetType.warmup,
        WorkoutSetType.warmup => WorkoutSetType.failure,
        WorkoutSetType.failure => WorkoutSetType.drop,
        WorkoutSetType.drop => WorkoutSetType.working,
      };

  @override
  Widget build(BuildContext context) {
    final weightDisplay = set.weightKg == null
        ? ''
        : unit.fromKg(set.weightKg ?? 0).toStringAsFixed(
              unit.fromKg(set.weightKg ?? 0) ==
                      unit.fromKg(set.weightKg ?? 0).roundToDouble()
                  ? 0
                  : 1,
            );
    final repsDisplay = set.reps?.toString() ?? '';
    final rpeDisplay = set.rpe?.toString() ?? '';

    return Dismissible(
      key: ValueKey('dismiss_set_${set.id.value}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 12),
        color: context.colorScheme.errorContainer,
        child: Icon(
          Icons.delete_outline_rounded,
          color: context.colorScheme.onErrorContainer,
          size: 18,
        ),
      ),
      onDismissed: (_) => context.read<ActiveWorkoutBloc>().add(
            ActiveWorkoutEvent.setRemoved(
              workoutExerciseId: workoutExerciseId,
              setId: set.id,
            ),
          ),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          color: set.isCompleted
              ? context.colors.success.withValues(alpha: 0.14)
              : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => context.read<ActiveWorkoutBloc>().add(
                    ActiveWorkoutEvent.setUpdated(
                      workoutExerciseId: workoutExerciseId,
                      updatedSet: set.copyWith(setType: _nextType(set.setType)),
                    ),
                  ),
              child: SizedBox(
                width: 34,
                height: 36,
                child: Center(
                  child: Text(
                    set.setType.shortCode.isEmpty
                        ? '$index'
                        : set.setType.shortCode,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: _typeColor(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 68,
              child: Text(
                switch (previousSet) {
                  WorkoutSetEntity(:final weightKg?, :final reps?) =>
                    '${unit.fromKg(weightKg).toStringAsFixed(0)}×$reps',
                  _ => '-',
                },
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _InlineNumberField(
                  value: weightDisplay,
                  hint: '0',
                  onSubmitted: (raw) {
                    final parsed = double.tryParse(raw);
                    final kg = parsed == null ? null : unit.toKg(parsed);
                    context.read<ActiveWorkoutBloc>().add(
                          ActiveWorkoutEvent.setUpdated(
                            workoutExerciseId: workoutExerciseId,
                            updatedSet: set.copyWith(weightKg: kg),
                          ),
                        );
                  },
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _InlineNumberField(
                  value: repsDisplay,
                  hint: '0',
                  integerOnly: true,
                  onSubmitted: (raw) {
                    context.read<ActiveWorkoutBloc>().add(
                          ActiveWorkoutEvent.setUpdated(
                            workoutExerciseId: workoutExerciseId,
                            updatedSet: set.copyWith(reps: int.tryParse(raw)),
                          ),
                        );
                  },
                ),
              ),
            ),
            if (showRpe)
              SizedBox(
                width: 46,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _InlineNumberField(
                    value: rpeDisplay,
                    hint: '-',
                    onSubmitted: (raw) {
                      final parsed = double.tryParse(raw);
                      final clamped = parsed?.clamp(1.0, 10.0);
                      context.read<ActiveWorkoutBloc>().add(
                            ActiveWorkoutEvent.setUpdated(
                              workoutExerciseId: workoutExerciseId,
                              updatedSet: set.copyWith(rpe: clamped),
                            ),
                          );
                    },
                  ),
                ),
              ),
            SemanticBox(
              identifier: TestKeys.setCompleteId(set.id.value),
              label: set.isCompleted ? 'Completed' : 'Complete set',
              button: true,
              child: IconButton(
                key: TestKeys.setComplete(set.id.value),
                icon: Icon(
                  _isPr
                      ? Icons.emoji_events_rounded
                      : set.isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                  color: _isPr
                      ? context.colors.prBadge
                      : set.isCompleted
                          ? context.colors.success
                          : context.colors.textMuted,
                ),
                onPressed: () => context.read<ActiveWorkoutBloc>().add(
                      ActiveWorkoutEvent.setCompletionToggled(
                        workoutExerciseId: workoutExerciseId,
                        setId: set.id,
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineNumberField extends StatefulWidget {
  const _InlineNumberField({
    required this.value,
    required this.hint,
    required this.onSubmitted,
    this.integerOnly = false,
  });

  final String value;
  final String hint;
  final bool integerOnly;
  final ValueChanged<String> onSubmitted;

  @override
  State<_InlineNumberField> createState() => _InlineNumberFieldState();
}

class _InlineNumberFieldState extends State<_InlineNumberField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant _InlineNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && _controller.text != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.numberWithOptions(decimal: !widget.integerOnly),
      decoration: InputDecoration(
        isDense: true,
        hintText: widget.hint,
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      ),
      onChanged: widget.onSubmitted,
    );
  }
}

class _RestTimerBar extends StatelessWidget {
  const _RestTimerBar();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<RestTimerCubit, RestTimerState>(
      builder: (context, state) {
        if (!state.isRunning) return const SizedBox.shrink();
        final mins = (state.remainingSeconds ~/ 60).toString().padLeft(2, '0');
        final secs = (state.remainingSeconds % 60).toString().padLeft(2, '0');
        return SemanticBox(
          identifier: TestKeys.restTimerBannerId,
          label: l10n.restTimerLabel,
          child: Container(
            key: TestKeys.restTimerBanner,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: context.colorScheme.secondaryContainer,
              border: Border(top: BorderSide(color: context.colors.border)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: state.progress),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      color: context.colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$mins:$secs',
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () =>
                          context.read<RestTimerCubit>().addSeconds(-15),
                      child: const Text('-15s'),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.read<RestTimerCubit>().addSeconds(15),
                      child: const Text('+15s'),
                    ),
                    FilledButton.tonal(
                      onPressed: () => context.read<RestTimerCubit>().skip(),
                      child: Text(l10n.skipRest),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ExercisePickerSheet extends StatelessWidget {
  const _ExercisePickerSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                decoration: InputDecoration(
                  hintText: l10n.searchExercisesHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
                onChanged: (q) => context
                    .read<ExercisesBloc>()
                    .add(ExercisesEvent.searchChanged(q)),
              ),
            ),
            Expanded(
              child: BlocBuilder<ExercisesBloc, ExercisesState>(
                builder: (context, state) {
                  final list = state.filteredExercises;
                  return ListView.builder(
                    controller: scrollController,
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final ex = list[index];
                      return ListTile(
                        title: Text(ex.name),
                        subtitle: Text(
                          '${ex.primaryMuscle.displayName} · ${ex.equipment.displayName}',
                        ),
                        trailing: const Icon(Icons.add_circle_outline_rounded),
                        onTap: () => Navigator.of(context).pop(ex),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

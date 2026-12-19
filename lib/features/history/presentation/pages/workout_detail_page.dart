import 'dart:async';

import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/core/widgets/app_empty_state.dart';
import 'package:fitness_tracker/features/history/presentation/bloc/history_bloc.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/routines/presentation/bloc/routines_bloc.dart';
import 'package:fitness_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/workout_stats_calculator.dart';
import 'package:fitness_tracker/features/workout_log/presentation/bloc/active_workout_bloc.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class WorkoutDetailPage extends StatelessWidget {
  const WorkoutDetailPage({required this.workoutId, super.key});

  final String workoutId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final unit = context.watch<SettingsCubit>().state.weightUnit;
    final workouts = context.watch<HistoryBloc>().state.workouts;

    WorkoutSessionEntity? workout;
    for (final w in workouts) {
      if (w.id.value == workoutId) {
        workout = w;
        break;
      }
    }

    if (workout == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.workoutDetailTitle)),
        body: AppEmptyState(
          icon: Icons.history_rounded,
          title: l10n.noWorkoutsTitle,
          message: l10n.noWorkoutsMessage,
        ),
      );
    }

    final current = workout;
    final volume = WorkoutStatsCalculator.totalVolumeKg(current);
    final duration = WorkoutStatsCalculator.sessionDuration(current);

    return Scaffold(
      appBar: AppBar(
        title: Text(current.name),
        actions: [
          IconButton(
            tooltip: 'Save as Routine',
            icon: const Icon(Icons.bookmark_add_outlined),
            onPressed: () {
              const uuid = Uuid();
              final now = DateTime.now().toUtc();
              final routine = RoutineEntity(
                id: RoutineId('routine_${uuid.v4()}'),
                name: current.name,
                notes: current.notes,
                createdAt: now,
                updatedAt: now,
                exercises: [
                  for (var i = 0; i < current.exercises.length; i++)
                    RoutineExerciseEntity(
                      id: RoutineExerciseId('re_${uuid.v4()}'),
                      exerciseId: current.exercises[i].exerciseId,
                      exerciseName: current.exercises[i].exerciseName,
                      sortOrder: i,
                      targetSets: current.exercises[i].sets.isEmpty
                          ? 3
                          : current.exercises[i].sets.length,
                      targetWeightKg: current.exercises[i].sets.isEmpty
                          ? null
                          : current.exercises[i].sets.last.weightKg,
                      restSeconds: current.exercises[i].restSeconds,
                      notes: current.exercises[i].notes,
                    ),
                ],
              );
              context.read<RoutinesBloc>().add(RoutinesEvent.saved(routine));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Saved as Routine')),
              );
            },
          ),
          IconButton(
            tooltip: l10n.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              context
                  .read<ActiveWorkoutBloc>()
                  .add(ActiveWorkoutEvent.editPastWorkoutRequested(current));
              unawaited(context.push('/workout/active'));
            },
          ),
          IconButton(
            tooltip: l10n.delete,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () {
              context.read<HistoryBloc>().add(HistoryEvent.deleted(current));
              if (context.canPop()) context.pop();
            },
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(spacing.md),
        children: [
          Text(
            DateFormat('EEEE, MMM d, yyyy · HH:mm')
                .format((current.finishedAt ?? current.startedAt).toLocal()),
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          SizedBox(height: spacing.sm),
          Text(
            '${duration.inMinutes}m · ${unit.format(volume, decimals: 0)} · '
            '${WorkoutStatsCalculator.completedSetCount(current)} ${l10n.setsLabel}',
            style: context.textTheme.titleSmall?.copyWith(
              color: context.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (current.notes.isNotEmpty) ...[
            SizedBox(height: spacing.sm),
            Text(current.notes, style: context.textTheme.bodyMedium),
          ],
          SizedBox(height: spacing.md),
          for (final ex in current.exercises)
            Padding(
              padding: EdgeInsets.only(bottom: spacing.md),
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(spacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ex.exerciseName,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: spacing.sm),
                      for (var i = 0; i < ex.sets.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 36,
                                child: Text(
                                  ex.sets[i].setType.shortCode.isEmpty
                                      ? '${i + 1}'
                                      : ex.sets[i].setType.shortCode,
                                  style: context.textTheme.labelMedium,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '${ex.sets[i].weightKg == null ? '-' : unit.format(ex.sets[i].weightKg ?? 0)} × '
                                  '${ex.sets[i].reps ?? 0}',
                                  style: context.textTheme.bodyMedium,
                                ),
                              ),
                              if (ex.sets[i].rpe != null)
                                Text(
                                  'RPE ${ex.sets[i].rpe}',
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: context.colors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/core/widgets/app_empty_state.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/presentation/bloc/exercises_bloc.dart';
import 'package:fitness_tracker/features/history/presentation/bloc/history_bloc.dart';
import 'package:fitness_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class ExerciseDetailPage extends StatelessWidget {
  const ExerciseDetailPage({required this.exerciseId, super.key});

  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final unit = context.watch<SettingsCubit>().state.weightUnit;
    final all = context.watch<ExercisesBloc>().state.allExercises;
    final history = context.watch<HistoryBloc>().state.workouts;

    ExerciseEntity? exercise;
    for (final e in all) {
      if (e.id.value == exerciseId) {
        exercise = e;
        break;
      }
    }
    if (exercise == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.exercisesTitle)),
        body: AppEmptyState(
          icon: Icons.fitness_center_rounded,
          title: l10n.noExercisesTitle,
          message: l10n.noExercisesMessage,
        ),
      );
    }

    final current = exercise;
    final appearances = [
      for (final w in history)
        for (final ex in w.exercises)
          if (ex.exerciseId == current.id) (workout: w, exercise: ex),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(current.name),
        actions: [
          if (current.isCustom)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () {
                context
                    .read<ExercisesBloc>()
                    .add(ExercisesEvent.deleted(current));
                if (context.canPop()) context.pop();
              },
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(spacing.md),
        children: [
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              Chip(label: Text(current.primaryMuscle.displayName)),
              Chip(label: Text(current.equipment.displayName)),
              Chip(label: Text(current.category.displayName)),
            ],
          ),
          if (current.instructions.isNotEmpty) ...[
            SizedBox(height: spacing.md),
            Card(
              child: Padding(
                padding: EdgeInsets.all(spacing.md),
                child: Text(
                  current.instructions,
                  style: context.textTheme.bodyMedium,
                ),
              ),
            ),
          ],
          SizedBox(height: spacing.lg),
          Text(
            l10n.exerciseHistoryTitle,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: spacing.sm),
          if (appearances.isEmpty)
            AppEmptyState(
              icon: Icons.history_rounded,
              title: l10n.noWorkoutsTitle,
              message: l10n.noWorkoutsMessage,
            )
          else
            for (final item in appearances)
              Padding(
                padding: EdgeInsets.only(bottom: spacing.sm),
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(spacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.workout.name,
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              DateFormat('MMM d, yyyy').format(
                                (item.workout.finishedAt ??
                                        item.workout.startedAt)
                                    .toLocal(),
                              ),
                              style: context.textTheme.labelSmall?.copyWith(
                                color: context.colors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: spacing.xs),
                        for (final s in item.exercise.sets)
                          Text(
                            '${s.weightKg == null ? '-' : unit.format(s.weightKg ?? 0)} × ${s.reps ?? 0}',
                            style: context.textTheme.bodySmall,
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

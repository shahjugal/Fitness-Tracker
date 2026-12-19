import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:fitness_tracker/core/widgets/app_empty_state.dart';
import 'package:fitness_tracker/core/widgets/app_error_state.dart';
import 'package:fitness_tracker/core/widgets/app_loading_indicator.dart';
import 'package:fitness_tracker/core/widgets/semantic_box.dart';
import 'package:fitness_tracker/core/widgets/simple_bar_chart.dart';
import 'package:fitness_tracker/features/exercises/presentation/bloc/exercises_bloc.dart';
import 'package:fitness_tracker/features/history/domain/services/analytics_calculator.dart';
import 'package:fitness_tracker/features/history/presentation/bloc/history_bloc.dart';
import 'package:fitness_tracker/features/history/presentation/widgets/consistency_calendar_card.dart';
import 'package:fitness_tracker/features/history/presentation/widgets/muscle_breakdown_card.dart';
import 'package:fitness_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/workout_stats_calculator.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final unit = context.watch<SettingsCubit>().state.weightUnit;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.historyTitle),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: BlocConsumer<HistoryBloc, HistoryState>(
        listenWhen: (prev, curr) =>
            prev.deletedWorkoutName != curr.deletedWorkoutName &&
            curr.deletedWorkoutName != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.workoutDeleted),
              action: SnackBarAction(
                label: l10n.undo,
                onPressed: () => context
                    .read<HistoryBloc>()
                    .add(const HistoryEvent.undoRequested()),
              ),
            ),
          );
        },
        builder: (context, state) {
          switch (state.status) {
            case HistoryStatus.initial:
            case HistoryStatus.loading:
              return const AppLoadingIndicator();
            case HistoryStatus.failure:
              return AppErrorState(
                message: state.failure?.message ?? l10n.retry,
                retryLabel: l10n.retry,
                onRetry: () => context
                    .read<HistoryBloc>()
                    .add(const HistoryEvent.started()),
              );
            case HistoryStatus.success:
              if (state.workouts.isEmpty) {
                return AppEmptyState(
                  icon: Icons.history_rounded,
                  title: l10n.noWorkoutsTitle,
                  message: l10n.noWorkoutsMessage,
                );
              }
              final now = DateTime.now().toUtc();
              final buckets = WorkoutStatsCalculator.weeklyVolumeBuckets(
                state.workouts,
                referenceDate: now,
              );
              final streaks = AnalyticsCalculator.computeStreaks(
                state.workouts,
                referenceDate: now,
              );
              final catalog = context.watch<ExercisesBloc>().state.allExercises;
              final muscleSets = AnalyticsCalculator.weeklyMuscleSets(
                history: state.workouts,
                catalog: catalog,
                referenceDate: now,
              );
              final totalVolume = state.workouts.fold<double>(
                0,
                (sum, w) => sum + WorkoutStatsCalculator.totalVolumeKg(w),
              );
              final prs = state.personalRecords.values.toList()
                ..sort(
                  (a, b) =>
                      b.estimatedOneRepMaxKg.compareTo(a.estimatedOneRepMaxKg),
                );

              return ListView(
                padding: EdgeInsets.all(spacing.md),
                children: [
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(spacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.weeklyVolumeTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SizedBox(width: spacing.sm),
                              Text(
                                unit.format(totalVolume, decimals: 0),
                                style: context.textTheme.labelLarge?.copyWith(
                                  color: context.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: spacing.md),
                          SimpleBarChart(
                            data: [
                              for (final b in buckets)
                                BarChartDatum(
                                  label: DateFormat('M/d').format(b.weekStart),
                                  value: unit.fromKg(b.volumeKg),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  ConsistencyCalendarCard(stats: streaks),
                  SizedBox(height: spacing.md),
                  MuscleBreakdownCard(setsByMuscle: muscleSets),
                  if (prs.isNotEmpty) ...[
                    SizedBox(height: spacing.md),
                    Text(
                      l10n.personalRecordsTitle,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: spacing.sm),
                    SizedBox(
                      height: 116,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: prs.length > 6 ? 6 : prs.length,
                        separatorBuilder: (_, _) => SizedBox(width: spacing.sm),
                        itemBuilder: (context, i) {
                          final pr = prs[i];
                          return SizedBox(
                            width: 196,
                            child: Card(
                              child: Padding(
                                padding: EdgeInsets.all(spacing.sm + 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      pr.exerciseName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.textTheme.labelMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${l10n.bestWeightLabel}: ${unit.format(pr.maxWeightKg)} × ${pr.maxRepsAtWeight}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          context.textTheme.bodySmall?.copyWith(
                                        color: context.colors.prBadge,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${l10n.estOneRmLabel}: ${unit.format(pr.estimatedOneRepMaxKg)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          context.textTheme.labelSmall?.copyWith(
                                        color: context.colors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  SizedBox(height: spacing.lg),
                  for (final workout in state.workouts)
                    Padding(
                      padding: EdgeInsets.only(bottom: spacing.sm + 4),
                      child: _WorkoutHistoryCard(workout: workout),
                    ),
                ],
              );
          }
        },
      ),
    );
  }
}

class _WorkoutHistoryCard extends StatelessWidget {
  const _WorkoutHistoryCard({required this.workout});
  final WorkoutSessionEntity workout;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final l10n = context.l10n;
    final unit = context.watch<SettingsCubit>().state.weightUnit;
    final volume = WorkoutStatsCalculator.totalVolumeKg(workout);
    final duration = WorkoutStatsCalculator.sessionDuration(workout);
    final sets = WorkoutStatsCalculator.completedSetCount(workout);
    final dateLabel =
        DateFormat('EEE, MMM d · HH:mm').format((workout.finishedAt ?? workout.startedAt).toLocal());

    return Dismissible(
      key: ValueKey('dismiss_history_${workout.id.value}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: spacing.md),
        decoration: BoxDecoration(
          color: context.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(spacing.radiusMd),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: context.colorScheme.onErrorContainer,
        ),
      ),
      onDismissed: (_) =>
          context.read<HistoryBloc>().add(HistoryEvent.deleted(workout)),
      child: SemanticBox(
        identifier: TestKeys.historyItemId(workout.id.value),
        button: true,
        child: Card(
          key: TestKeys.historyItem(workout.id.value),
          child: InkWell(
            borderRadius: BorderRadius.circular(spacing.radiusMd),
            onTap: () => context.push('/history/${workout.id.value}'),
            child: Padding(
              padding: EdgeInsets.all(spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout.name,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateLabel,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                  SizedBox(height: spacing.sm + 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _MiniStat(
                        label: l10n.durationLabel,
                        value: '${duration.inMinutes}m',
                      ),
                      _MiniStat(
                        label: l10n.volumeLabel,
                        value: unit.format(volume, decimals: 0),
                      ),
                      _MiniStat(
                        label: l10n.setsLabel,
                        value: '$sets',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        Text(
          value,
          style: context.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

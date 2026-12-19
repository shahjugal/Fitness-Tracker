import 'dart:async';

import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:fitness_tracker/core/widgets/app_empty_state.dart';
import 'package:fitness_tracker/core/widgets/app_error_state.dart';
import 'package:fitness_tracker/core/widgets/app_loading_indicator.dart';
import 'package:fitness_tracker/core/widgets/semantic_box.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/routines/presentation/bloc/routines_bloc.dart';
import 'package:fitness_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fitness_tracker/features/workout_log/presentation/bloc/active_workout_bloc.dart';
import 'package:fitness_tracker/features/workout_log/presentation/widgets/calculators_sheet.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

class WorkoutHubPage extends StatelessWidget {
  const WorkoutHubPage({super.key});

  Future<void> _showNewFolderDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Folder'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Folder name'),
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
    if (name != null && name.isNotEmpty && context.mounted) {
      context.read<RoutinesBloc>().add(
            RoutinesEvent.folderSaved(
              RoutineFolderEntity(
                id: RoutineFolderId('folder_${const Uuid().v4()}'),
                name: name,
                sortOrder: context.read<RoutinesBloc>().state.folders.length,
              ),
            ),
          );
    }
  }

  Future<void> _showCalculators(BuildContext context) async {
    final unit = context.read<SettingsCubit>().state.weightUnit;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CalculatorsSheet(unit: unit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.workoutHubTitle),
        actions: [
          IconButton(
            tooltip: 'Calculators',
            icon: const Icon(Icons.calculate_outlined),
            onPressed: () => unawaited(_showCalculators(context)),
          ),
          IconButton(
            tooltip: l10n.accountTitle,
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => unawaited(context.push('/account')),
          ),
          SemanticBox(
            identifier: TestKeys.settingsButtonId,
            label: l10n.settingsTitle,
            button: true,
            child: IconButton(
              key: TestKeys.settingsButton,
              tooltip: l10n.settingsTitle,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => unawaited(context.push('/settings')),
            ),
          ),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<ActiveWorkoutBloc, ActiveWorkoutState>(
            listenWhen: (prev, curr) =>
                prev.status != curr.status &&
                curr.status == ActiveWorkoutStatus.finished,
            listener: (context, state) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.workoutFinished)),
              );
            },
          ),
          BlocListener<RoutinesBloc, RoutinesState>(
            listenWhen: (prev, curr) =>
                prev.deletedRoutineName != curr.deletedRoutineName &&
                curr.deletedRoutineName != null,
            listener: (context, state) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.routineDeleted),
                  action: SnackBarAction(
                    label: l10n.undo,
                    onPressed: () => context
                        .read<RoutinesBloc>()
                        .add(const RoutinesEvent.undoRequested()),
                  ),
                ),
              );
            },
          ),
        ],
        child: ListView(
          padding: EdgeInsets.all(spacing.md),
          children: [
            BlocBuilder<ActiveWorkoutBloc, ActiveWorkoutState>(
              builder: (context, activeState) {
                final session = activeState.session;
                if (activeState.status == ActiveWorkoutStatus.active &&
                    session != null) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: spacing.md),
                    child: Card(
                      color: context.colorScheme.primaryContainer,
                      child: Padding(
                        padding: EdgeInsets.all(spacing.md),
                        child: Row(
                          children: [
                            Icon(
                              Icons.fitness_center_rounded,
                              color: context.colorScheme.onPrimaryContainer,
                            ),
                            SizedBox(width: spacing.sm + 4),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.activeWorkoutInProgress,
                                    style: context.textTheme.labelMedium?.copyWith(
                                      color: context
                                          .colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  Text(
                                    session.name,
                                    style: context.textTheme.titleMedium?.copyWith(
                                      color: context
                                          .colorScheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SemanticBox(
                              identifier: TestKeys.resumeWorkoutId,
                              button: true,
                              child: FilledButton(
                                key: TestKeys.resumeWorkout,
                                onPressed: () => context.push('/workout/active'),
                                child: Text(l10n.resumeActiveWorkout),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            Text(
              l10n.quickStartHeading,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: spacing.sm),
            SemanticBox(
              identifier: TestKeys.startEmptyWorkoutId,
              label: l10n.startEmptyWorkout,
              button: true,
              child: FilledButton.icon(
                key: TestKeys.startEmptyWorkout,
                onPressed: () {
                  context.read<ActiveWorkoutBloc>().add(
                        const ActiveWorkoutEvent.startEmptyRequested(
                          name: 'Quick Workout',
                        ),
                      );
                  unawaited(context.push('/workout/active'));
                },
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.startEmptyWorkout),
              ),
            ),
            SizedBox(height: spacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.routinesHeading,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SemanticBox(
                  identifier: TestKeys.createRoutineId,
                  label: l10n.newRoutine,
                  button: true,
                  child: TextButton.icon(
                    key: TestKeys.createRoutine,
                    onPressed: () => context.push('/routines/new'),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.newRoutine),
                  ),
                ),
              ],
            ),
            SizedBox(height: spacing.sm),
            BlocBuilder<RoutinesBloc, RoutinesState>(
              builder: (context, state) {
                switch (state.status) {
                  case RoutinesStatus.initial:
                  case RoutinesStatus.loading:
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: AppLoadingIndicator(),
                    );
                  case RoutinesStatus.failure:
                    return AppErrorState(
                      message: state.failure?.message ?? l10n.retry,
                      retryLabel: l10n.retry,
                      onRetry: () => context
                          .read<RoutinesBloc>()
                          .add(const RoutinesEvent.started()),
                    );
                  case RoutinesStatus.success:
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 44,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(right: spacing.sm),
                                child: ChoiceChip(
                                  label: const Text('All'),
                                  selected: state.selectedFolderId == null,
                                  onSelected: (_) => context
                                      .read<RoutinesBloc>()
                                      .add(
                                        const RoutinesEvent.folderSelected(
                                          null,
                                        ),
                                      ),
                                ),
                              ),
                              for (final folder in state.folders)
                                Padding(
                                  padding: EdgeInsets.only(right: spacing.sm),
                                  child: ChoiceChip(
                                    label: Text(folder.name),
                                    selected:
                                        state.selectedFolderId == folder.id,
                                    onSelected: (_) => context
                                        .read<RoutinesBloc>()
                                        .add(
                                          RoutinesEvent.folderSelected(
                                            folder.id,
                                          ),
                                        ),
                                  ),
                                ),
                              ActionChip(
                                avatar: const Icon(
                                  Icons.create_new_folder_outlined,
                                  size: 16,
                                ),
                                label: const Text('Folder'),
                                onPressed: () =>
                                    unawaited(_showNewFolderDialog(context)),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: spacing.sm + 4),
                        if (state.filteredRoutines.isEmpty)
                          AppEmptyState(
                            icon: Icons.list_alt_rounded,
                            title: l10n.noRoutinesTitle,
                            message: l10n.noRoutinesMessage,
                          )
                        else
                          for (final routine in state.filteredRoutines)
                            Padding(
                              padding: EdgeInsets.only(bottom: spacing.sm + 4),
                              child: _RoutineCard(routine: routine),
                            ),
                      ],
                    );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({required this.routine});
  final RoutineEntity routine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final unit = context.watch<SettingsCubit>().state.weightUnit;
    final preview = routine.exercises.map((e) => e.exerciseName).join(' · ');

    return Dismissible(
      key: ValueKey('dismiss_routine_${routine.id.value}'),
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
          context.read<RoutinesBloc>().add(RoutinesEvent.deleted(routine)),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      routine.name,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Duplicate',
                    icon: const Icon(Icons.copy_outlined, size: 19),
                    onPressed: () => context
                        .read<RoutinesBloc>()
                        .add(RoutinesEvent.duplicated(routine)),
                  ),
                  IconButton(
                    tooltip: l10n.edit,
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () =>
                        context.push('/routines/${routine.id.value}'),
                  ),
                ],
              ),
              if (preview.isNotEmpty) ...[
                SizedBox(height: spacing.xs),
                Text(
                  preview,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ],
              SizedBox(height: spacing.sm + 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      routine.exercises.isNotEmpty &&
                              routine.exercises.first.targetWeightKg != null
                          ? '${routine.exercises.length} exercises · ${unit.format(routine.exercises.first.targetWeightKg ?? 0)}'
                          : '${routine.exercises.length} exercises',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                  ),
                  SizedBox(width: spacing.sm),
                  SemanticBox(
                    identifier: TestKeys.routineStartId(routine.id.value),
                    label: '${l10n.startRoutine} ${routine.name}',
                    button: true,
                    child: FilledButton.tonalIcon(
                      key: TestKeys.routineStart(routine.id.value),
                      onPressed: () {
                        context.read<ActiveWorkoutBloc>().add(
                              ActiveWorkoutEvent.startFromRoutineRequested(
                                routine,
                              ),
                            );
                        unawaited(context.push('/workout/active'));
                      },
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(l10n.startRoutine),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

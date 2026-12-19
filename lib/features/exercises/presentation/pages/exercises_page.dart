import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:fitness_tracker/core/widgets/app_empty_state.dart';
import 'package:fitness_tracker/core/widgets/app_error_state.dart';
import 'package:fitness_tracker/core/widgets/app_loading_indicator.dart';
import 'package:fitness_tracker/core/widgets/semantic_box.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/exercises/presentation/bloc/exercises_bloc.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

class ExercisesPage extends StatelessWidget {
  const ExercisesPage({super.key});

  Future<void> _showCreateSheet(BuildContext context) async {
    final bloc = context.read<ExercisesBloc>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const _CreateExerciseSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.exercisesTitle),
        actions: [
          SemanticBox(
            identifier: TestKeys.createExerciseId,
            label: l10n.newExercise,
            button: true,
            child: IconButton(
              key: TestKeys.createExercise,
              tooltip: l10n.newExercise,
              icon: const Icon(Icons.add_rounded),
              onPressed: () => _showCreateSheet(context),
            ),
          ),
        ],
      ),
      body: BlocConsumer<ExercisesBloc, ExercisesState>(
        listenWhen: (prev, curr) =>
            prev.deletedExerciseName != curr.deletedExerciseName &&
            curr.deletedExerciseName != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.deletedExerciseName ?? l10n.delete),
              action: SnackBarAction(
                label: l10n.undo,
                onPressed: () => context
                    .read<ExercisesBloc>()
                    .add(const ExercisesEvent.undoRequested()),
              ),
            ),
          );
        },
        builder: (context, state) {
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.md,
                  spacing.sm,
                  spacing.md,
                  spacing.sm,
                ),
                child: SemanticBox(
                  identifier: TestKeys.exerciseSearchFieldId,
                  label: l10n.searchExercisesHint,
                  child: TextField(
                    key: TestKeys.exerciseSearchField,
                    decoration: InputDecoration(
                      hintText: l10n.searchExercisesHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                    onChanged: (q) => context
                        .read<ExercisesBloc>()
                        .add(ExercisesEvent.searchChanged(q)),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: spacing.md),
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: spacing.sm),
                      child: FilterChip(
                        label: Text(l10n.allMuscles),
                        selected: state.selectedMuscle == null,
                        onSelected: (_) => context.read<ExercisesBloc>().add(
                              const ExercisesEvent.muscleFilterChanged(null),
                            ),
                      ),
                    ),
                    for (final muscle in MuscleGroup.values)
                      Padding(
                        padding: EdgeInsets.only(right: spacing.sm),
                        child: FilterChip(
                          label: Text(muscle.displayName),
                          selected: state.selectedMuscle == muscle,
                          onSelected: (_) => context.read<ExercisesBloc>().add(
                                ExercisesEvent.muscleFilterChanged(muscle),
                              ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: spacing.xs),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: spacing.md),
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: spacing.sm),
                      child: FilterChip(
                        visualDensity: VisualDensity.compact,
                        label: const Text('Any Gear'),
                        selected: state.selectedEquipment == null,
                        onSelected: (_) => context.read<ExercisesBloc>().add(
                              const ExercisesEvent.equipmentFilterChanged(null),
                            ),
                      ),
                    ),
                    for (final eq in EquipmentType.values)
                      Padding(
                        padding: EdgeInsets.only(right: spacing.sm),
                        child: FilterChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(eq.displayName),
                          selected: state.selectedEquipment == eq,
                          onSelected: (_) => context.read<ExercisesBloc>().add(
                                ExercisesEvent.equipmentFilterChanged(eq),
                              ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: spacing.sm),
              Expanded(
                child: switch (state.status) {
                  ExercisesStatus.initial ||
                  ExercisesStatus.loading =>
                    const AppLoadingIndicator(),
                  ExercisesStatus.failure => AppErrorState(
                      message: state.failure?.message ?? l10n.retry,
                      retryLabel: l10n.retry,
                      onRetry: () => context
                          .read<ExercisesBloc>()
                          .add(const ExercisesEvent.started()),
                    ),
                  ExercisesStatus.success => state.filteredExercises.isEmpty
                      ? AppEmptyState(
                          icon: Icons.search_off_rounded,
                          title: l10n.noExercisesTitle,
                          message: l10n.noExercisesMessage,
                          action: FilledButton.icon(
                            onPressed: () => _showCreateSheet(context),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.newExercise),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.all(spacing.md),
                          itemCount: state.filteredExercises.length,
                          separatorBuilder: (_, _) =>
                              SizedBox(height: spacing.sm),
                          itemBuilder: (context, index) {
                            final ex = state.filteredExercises[index];
                            return SemanticBox(
                              identifier: TestKeys.exerciseItemId(ex.id.value),
                              button: true,
                              child: Card(
                                key: TestKeys.exerciseItem(ex.id.value),
                                child: ListTile(
                                  title: Text(
                                    ex.name,
                                    style:
                                        context.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${ex.primaryMuscle.displayName} · ${ex.equipment.displayName}',
                                    style: context.textTheme.bodySmall?.copyWith(
                                      color: context.colors.textMuted,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                  onTap: () =>
                                      context.push('/exercises/${ex.id.value}'),
                                ),
                              ),
                            );
                          },
                        ),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CreateExerciseSheet extends StatefulWidget {
  const _CreateExerciseSheet();

  @override
  State<_CreateExerciseSheet> createState() => _CreateExerciseSheetState();
}

class _CreateExerciseSheetState extends State<_CreateExerciseSheet> {
  final _nameController = TextEditingController();
  final _instructionsController = TextEditingController();
  MuscleGroup _muscle = MuscleGroup.chest;
  EquipmentType _equipment = EquipmentType.barbell;
  ExerciseCategory _category = ExerciseCategory.weightedReps;

  @override
  void dispose() {
    _nameController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final exercise = ExerciseEntity(
      id: ExerciseId('ex_custom_${const Uuid().v4()}'),
      name: name,
      primaryMuscle: _muscle,
      equipment: _equipment,
      category: _category,
      instructions: _instructionsController.text.trim(),
      isCustom: true,
    );
    context.read<ExercisesBloc>().add(ExercisesEvent.created(exercise));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.newExercise,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.exerciseNameLabel),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<MuscleGroup>(
              initialValue: _muscle,
              decoration: InputDecoration(labelText: l10n.muscleGroupLabel),
              items: [
                for (final m in MuscleGroup.values)
                  DropdownMenuItem(value: m, child: Text(m.displayName)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _muscle = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<EquipmentType>(
              initialValue: _equipment,
              decoration: InputDecoration(labelText: l10n.equipmentLabel),
              items: [
                for (final e in EquipmentType.values)
                  DropdownMenuItem(value: e, child: Text(e.displayName)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _equipment = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ExerciseCategory>(
              initialValue: _category,
              decoration: InputDecoration(labelText: l10n.categoryLabel),
              items: [
                for (final c in ExerciseCategory.values)
                  DropdownMenuItem(value: c, child: Text(c.displayName)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _instructionsController,
              maxLines: 2,
              decoration: InputDecoration(labelText: l10n.instructionsLabel),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

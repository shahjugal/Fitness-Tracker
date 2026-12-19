import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:fitness_tracker/core/widgets/app_empty_state.dart';
import 'package:fitness_tracker/core/widgets/app_error_state.dart';
import 'package:fitness_tracker/core/widgets/app_loading_indicator.dart';
import 'package:fitness_tracker/core/widgets/semantic_box.dart';
import 'package:fitness_tracker/core/widgets/simple_line_chart.dart';
import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';
import 'package:fitness_tracker/features/body_measurements/presentation/bloc/body_measurements_bloc.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class BodyMeasurementsPage extends StatelessWidget {
  const BodyMeasurementsPage({super.key});

  String _formatMetric(
    double value,
    MeasurementMetric metric,
    WeightUnit weightUnit,
    LengthUnit lengthUnit,
  ) =>
      switch (metric) {
        MeasurementMetric.weight => weightUnit.format(value),
        MeasurementMetric.bodyFat => '${value.toStringAsFixed(1)}%',
        MeasurementMetric.waist ||
        MeasurementMetric.chest ||
        MeasurementMetric.arms ||
        MeasurementMetric.thighs ||
        MeasurementMetric.hips ||
        MeasurementMetric.shoulders =>
          lengthUnit.format(value),
      };

  double _convertMetric(
    double value,
    MeasurementMetric metric,
    WeightUnit weightUnit,
    LengthUnit lengthUnit,
  ) =>
      switch (metric) {
        MeasurementMetric.weight => weightUnit.fromKg(value),
        MeasurementMetric.bodyFat => value,
        MeasurementMetric.waist ||
        MeasurementMetric.chest ||
        MeasurementMetric.arms ||
        MeasurementMetric.thighs ||
        MeasurementMetric.hips ||
        MeasurementMetric.shoulders =>
          lengthUnit.fromCm(value),
      };

  Future<void> _showLogSheet(BuildContext context) async {
    final bloc = context.read<BodyMeasurementsBloc>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const _LogMeasurementSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final prefs = context.watch<SettingsCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bodyTitle),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      floatingActionButton: SemanticBox(
        identifier: TestKeys.addMeasurementId,
        label: l10n.logMeasurement,
        button: true,
        child: FloatingActionButton.extended(
          key: TestKeys.addMeasurement,
          onPressed: () => _showLogSheet(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.logMeasurement),
        ),
      ),
      body: BlocConsumer<BodyMeasurementsBloc, BodyMeasurementsState>(
        listenWhen: (prev, curr) =>
            prev.showDeletedUndo != curr.showDeletedUndo &&
            curr.showDeletedUndo,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.measurementDeleted),
              action: SnackBarAction(
                label: l10n.undo,
                onPressed: () => context
                    .read<BodyMeasurementsBloc>()
                    .add(const BodyMeasurementsEvent.undoRequested()),
              ),
            ),
          );
        },
        builder: (context, state) {
          switch (state.status) {
            case BodyMeasurementsStatus.initial:
            case BodyMeasurementsStatus.loading:
              return const AppLoadingIndicator();
            case BodyMeasurementsStatus.failure:
              return AppErrorState(
                message: state.failure?.message ?? l10n.retry,
                retryLabel: l10n.retry,
                onRetry: () => context
                    .read<BodyMeasurementsBloc>()
                    .add(const BodyMeasurementsEvent.started()),
              );
            case BodyMeasurementsStatus.success:
              if (state.measurements.isEmpty) {
                return AppEmptyState(
                  icon: Icons.monitor_weight_outlined,
                  title: l10n.noMeasurementsTitle,
                  message: l10n.noMeasurementsMessage,
                );
              }
              final metric = state.selectedMetric;
              final series = state.measurements.reversed
                  .where((m) => m.valueForMetric(metric) != null)
                  .toList();
              final latestVal =
                  series.isEmpty ? null : series.last.valueForMetric(metric);
              final firstVal =
                  series.isEmpty ? null : series.first.valueForMetric(metric);
              final delta = (latestVal != null && firstVal != null)
                  ? latestVal - firstVal
                  : null;

              return ListView(
                padding: EdgeInsets.fromLTRB(
                  spacing.md,
                  spacing.sm,
                  spacing.md,
                  96,
                ),
                children: [
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final m in MeasurementMetric.values)
                          Padding(
                            padding: EdgeInsets.only(right: spacing.sm),
                            child: ChoiceChip(
                              label: Text(m.displayName),
                              selected: metric == m,
                              onSelected: (_) => context
                                  .read<BodyMeasurementsBloc>()
                                  .add(BodyMeasurementsEvent.metricSelected(m)),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(spacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.latestLabel,
                                    style:
                                        context.textTheme.labelSmall?.copyWith(
                                      color: context.colors.textMuted,
                                    ),
                                  ),
                                  Text(
                                    latestVal == null
                                        ? '-'
                                        : _formatMetric(
                                            latestVal,
                                            metric,
                                            prefs.weightUnit,
                                            prefs.lengthUnit,
                                          ),
                                    style: context.textTheme.headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                              if (delta != null)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      l10n.changeLabel,
                                      style: context.textTheme.labelSmall
                                          ?.copyWith(
                                        color: context.colors.textMuted,
                                      ),
                                    ),
                                    Text(
                                      '${delta >= 0 ? '+' : ''}${_convertMetric(delta, metric, prefs.weightUnit, prefs.lengthUnit).toStringAsFixed(1)}',
                                      style: context.textTheme.titleMedium
                                          ?.copyWith(
                                        color: context.colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          SizedBox(height: spacing.md),
                          if (series.isNotEmpty)
                            SimpleLineChart(
                              data: [
                                for (final m in series)
                                  LineChartDatum(
                                    label:
                                        DateFormat('M/d').format(m.recordedAt),
                                    value: _convertMetric(
                                      m.valueForMetric(metric) ?? 0,
                                      metric,
                                      prefs.weightUnit,
                                      prefs.lengthUnit,
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  for (final entry in state.measurements)
                    Padding(
                      padding: EdgeInsets.only(bottom: spacing.sm),
                      child: Dismissible(
                        key: ValueKey('dismiss_bm_${entry.id.value}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.only(right: spacing.md),
                          decoration: BoxDecoration(
                            color: context.colorScheme.errorContainer,
                            borderRadius:
                                BorderRadius.circular(spacing.radiusMd),
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: context.colorScheme.onErrorContainer,
                          ),
                        ),
                        onDismissed: (_) => context
                            .read<BodyMeasurementsBloc>()
                            .add(BodyMeasurementsEvent.deleted(entry)),
                        child: Card(
                          child: ListTile(
                            title: Text(
                              DateFormat('EEE, MMM d, yyyy')
                                  .format(entry.recordedAt.toLocal()),
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: entry.notes.isEmpty
                                ? null
                                : Text(entry.notes),
                            trailing: Text(
                              entry.valueForMetric(metric) == null
                                  ? '-'
                                  : _formatMetric(
                                      entry.valueForMetric(metric) ?? 0,
                                      metric,
                                      prefs.weightUnit,
                                      prefs.lengthUnit,
                                    ),
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
          }
        },
      ),
    );
  }
}

class _LogMeasurementSheet extends StatefulWidget {
  const _LogMeasurementSheet();

  @override
  State<_LogMeasurementSheet> createState() => _LogMeasurementSheetState();
}

class _LogMeasurementSheetState extends State<_LogMeasurementSheet> {
  final _weight = TextEditingController();
  final _bodyFat = TextEditingController();
  final _waist = TextEditingController();
  final _chest = TextEditingController();
  final _arm = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _weight.dispose();
    _bodyFat.dispose();
    _waist.dispose();
    _chest.dispose();
    _arm.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    final prefs = context.read<SettingsCubit>().state;
    final weightRaw = double.tryParse(_weight.text.trim());
    final fatRaw = double.tryParse(_bodyFat.text.trim());
    final waistRaw = double.tryParse(_waist.text.trim());
    final chestRaw = double.tryParse(_chest.text.trim());
    final armRaw = double.tryParse(_arm.text.trim());
    if (weightRaw == null &&
        fatRaw == null &&
        waistRaw == null &&
        chestRaw == null &&
        armRaw == null) {
      return;
    }

    final measurement = BodyMeasurementEntity(
      id: MeasurementId('bm_${const Uuid().v4()}'),
      recordedAt: DateTime.now().toUtc(),
      weightKg: weightRaw == null ? null : prefs.weightUnit.toKg(weightRaw),
      bodyFatPercent: fatRaw,
      waistCm: waistRaw == null ? null : prefs.lengthUnit.toCm(waistRaw),
      chestCm: chestRaw == null ? null : prefs.lengthUnit.toCm(chestRaw),
      rightArmCm: armRaw == null ? null : prefs.lengthUnit.toCm(armRaw),
      notes: _notes.text.trim(),
    );
    context
        .read<BodyMeasurementsBloc>()
        .add(BodyMeasurementsEvent.saved(measurement));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prefs = context.watch<SettingsCubit>().state;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.logMeasurement,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SemanticBox(
              identifier: TestKeys.measurementWeightFieldId,
              label: 'Weight',
              child: TextField(
                key: TestKeys.measurementWeightField,
                controller: _weight,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Weight (${prefs.weightUnit.label})',
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bodyFat,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Body Fat (%)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _waist,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Waist (${prefs.lengthUnit.label})',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _chest,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Chest (${prefs.lengthUnit.label})',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _arm,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Right Arm (${prefs.lengthUnit.label})',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              decoration: InputDecoration(labelText: l10n.notesLabel),
            ),
            const SizedBox(height: 16),
            SemanticBox(
              identifier: TestKeys.saveMeasurementId,
              label: l10n.save,
              button: true,
              child: FilledButton(
                key: TestKeys.saveMeasurement,
                onPressed: _save,
                child: Text(l10n.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

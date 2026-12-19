import 'dart:async';
import 'dart:io';

import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:fitness_tracker/core/widgets/app_empty_state.dart';
import 'package:fitness_tracker/core/widgets/app_error_state.dart';
import 'package:fitness_tracker/core/widgets/app_loading_indicator.dart';
import 'package:fitness_tracker/core/widgets/semantic_box.dart';
import 'package:fitness_tracker/core/widgets/simple_line_chart.dart';
import 'package:fitness_tracker/features/body_measurements/data/services/progress_photo_store.dart';
import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';
import 'package:fitness_tracker/features/body_measurements/presentation/bloc/body_measurements_bloc.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class BodyMeasurementsPage extends StatefulWidget {
  const BodyMeasurementsPage({super.key});

  @override
  State<BodyMeasurementsPage> createState() => _BodyMeasurementsPageState();
}

class _BodyMeasurementsPageState extends State<BodyMeasurementsPage> {
  final _photoStore = ProgressPhotoStore();
  List<String> _photoPaths = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_loadPhotos());
  }

  Future<void> _loadPhotos() async {
    final paths = await _photoStore.listPaths();
    if (mounted) {
      setState(() => _photoPaths = paths);
    }
  }

  Future<void> _addPhoto() async {
    final path = await _photoStore.addFromGallery();
    if (path != null) {
      await _loadPhotos();
    }
  }

  Future<void> _deletePhoto(String path) async {
    await _photoStore.deletePath(path);
    await _loadPhotos();
  }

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

  Future<void> _showLogSheet(
    BuildContext context, {
    BodyMeasurementEntity? existing,
  }) async {
    final bloc = context.read<BodyMeasurementsBloc>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _LogMeasurementSheet(existing: existing),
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
            onPressed: () => unawaited(context.push('/settings')),
          ),
        ],
      ),
      floatingActionButton: SemanticBox(
        identifier: TestKeys.addMeasurementId,
        label: l10n.logMeasurement,
        button: true,
        child: FloatingActionButton.extended(
          key: TestKeys.addMeasurement,
          onPressed: () => unawaited(_showLogSheet(context)),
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
                  if (!kIsWeb) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Progress Photos',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: spacing.sm),
                        TextButton.icon(
                          onPressed: () => unawaited(_addPhoto()),
                          icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                          label: const Text('Add Photo'),
                        ),
                      ],
                    ),
                    if (_photoPaths.isNotEmpty)
                      SizedBox(
                        height: 112,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _photoPaths.length,
                          separatorBuilder: (_, _) =>
                              SizedBox(width: spacing.sm),
                          itemBuilder: (context, i) {
                            final path = _photoPaths[i];
                            return Stack(
                              children: [
                                ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(spacing.radiusSm),
                                  child: Image.file(
                                    File(path),
                                    width: 96,
                                    height: 112,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: IconButton.filledTonal(
                                    visualDensity: VisualDensity.compact,
                                    iconSize: 16,
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () =>
                                        unawaited(_deletePhoto(path)),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    SizedBox(height: spacing.sm),
                  ],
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
                            onTap: () => unawaited(
                              _showLogSheet(context, existing: entry),
                            ),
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
  const _LogMeasurementSheet({this.existing});
  final BodyMeasurementEntity? existing;

  @override
  State<_LogMeasurementSheet> createState() => _LogMeasurementSheetState();
}

class _LogMeasurementSheetState extends State<_LogMeasurementSheet> {
  final _weight = TextEditingController();
  final _bodyFat = TextEditingController();
  final _neck = TextEditingController();
  final _shoulders = TextEditingController();
  final _chest = TextEditingController();
  final _waist = TextEditingController();
  final _hips = TextEditingController();
  final _leftArm = TextEditingController();
  final _rightArm = TextEditingController();
  final _leftThigh = TextEditingController();
  final _rightThigh = TextEditingController();
  final _calves = TextEditingController();
  final _notes = TextEditingController();
  DateTime _recordedAt = DateTime.now().toUtc();
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    final e = widget.existing;
    if (e == null) return;
    final prefs = context.read<SettingsCubit>().state;
    _recordedAt = e.recordedAt;
    String fw(double? kg) =>
        kg == null ? '' : prefs.weightUnit.fromKg(kg).toStringAsFixed(1);
    String fl(double? cm) =>
        cm == null ? '' : prefs.lengthUnit.fromCm(cm).toStringAsFixed(1);
    _weight.text = fw(e.weightKg);
    _bodyFat.text = e.bodyFatPercent?.toStringAsFixed(1) ?? '';
    _neck.text = fl(e.neckCm);
    _shoulders.text = fl(e.shouldersCm);
    _chest.text = fl(e.chestCm);
    _waist.text = fl(e.waistCm);
    _hips.text = fl(e.hipsCm);
    _leftArm.text = fl(e.leftArmCm);
    _rightArm.text = fl(e.rightArmCm);
    _leftThigh.text = fl(e.leftThighCm);
    _rightThigh.text = fl(e.rightThighCm);
    _calves.text = fl(e.calvesCm);
    _notes.text = e.notes;
  }

  @override
  void dispose() {
    for (final c in [
      _weight,
      _bodyFat,
      _neck,
      _shoulders,
      _chest,
      _waist,
      _hips,
      _leftArm,
      _rightArm,
      _leftThigh,
      _rightThigh,
      _calves,
      _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _recordedAt.toLocal(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null && mounted) {
      setState(
        () => _recordedAt = DateTime.utc(picked.year, picked.month, picked.day, 8),
      );
    }
  }

  void _save() {
    final prefs = context.read<SettingsCubit>().state;
    double? parseLen(TextEditingController c) {
      final v = double.tryParse(c.text.trim());
      return v == null ? null : prefs.lengthUnit.toCm(v);
    }

    final weightRaw = double.tryParse(_weight.text.trim());
    final fatRaw = double.tryParse(_bodyFat.text.trim());
    final measurement = BodyMeasurementEntity(
      id: widget.existing?.id ?? MeasurementId('bm_${const Uuid().v4()}'),
      recordedAt: _recordedAt,
      weightKg: weightRaw == null ? null : prefs.weightUnit.toKg(weightRaw),
      bodyFatPercent: fatRaw,
      neckCm: parseLen(_neck),
      shouldersCm: parseLen(_shoulders),
      chestCm: parseLen(_chest),
      waistCm: parseLen(_waist),
      hipsCm: parseLen(_hips),
      leftArmCm: parseLen(_leftArm),
      rightArmCm: parseLen(_rightArm),
      leftThighCm: parseLen(_leftThigh),
      rightThighCm: parseLen(_rightThigh),
      calvesCm: parseLen(_calves),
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
    final lenLabel = prefs.lengthUnit.label;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.existing == null
                        ? l10n.logMeasurement
                        : 'Edit Measurement',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => unawaited(_pickDate()),
                  icon: const Icon(Icons.calendar_today_outlined, size: 16),
                  label: Text(DateFormat('MMM d, yyyy').format(_recordedAt.toLocal())),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SemanticBox(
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
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _bodyFat,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Body Fat (%)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _waist,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: 'Waist ($lenLabel)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _chest,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: 'Chest ($lenLabel)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _neck,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: 'Neck ($lenLabel)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _shoulders,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        InputDecoration(labelText: 'Shoulders ($lenLabel)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _hips,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: 'Hips ($lenLabel)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _calves,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: 'Calves ($lenLabel)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _leftArm,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: 'L Arm ($lenLabel)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _rightArm,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: 'R Arm ($lenLabel)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _leftThigh,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        InputDecoration(labelText: 'L Thigh ($lenLabel)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _rightThigh,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        InputDecoration(labelText: 'R Thigh ($lenLabel)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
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

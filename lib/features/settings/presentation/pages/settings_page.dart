import 'dart:async';

import 'package:fitness_tracker/app/config/app_config.dart';
import 'package:fitness_tracker/app/di/injection.dart';
import 'package:fitness_tracker/app/theme/app_theme_id.dart';
import 'package:fitness_tracker/app/theme/cubit/theme_cubit.dart';
import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/core/auth/presentation/bloc/auth_bloc.dart';
import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/widgets/semantic_box.dart';
import 'package:fitness_tracker/features/data_export/domain/usecases/export_data_usecases.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:talker_flutter/talker_flutter.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.appConfig,
    required this.talker,
    super.key,
  });

  final AppConfig appConfig;
  final Talker talker;

  Future<void> _previewCsv(
    BuildContext context, {
    required String title,
    required Result<String, Failure> result,
  }) async {
    final l10n = context.l10n;
    switch (result) {
      case Success(:final value):
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (sheetContext) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: sheetContext.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: SelectableText(
                      value,
                      style: sheetContext.textTheme.bodySmall,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: value));
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.exportCopied)),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: Text(l10n.exportCopyCsv),
                ),
              ],
            ),
          ),
        );
      case Err(:final failure):
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
        }
    }
  }

  Future<void> _shareWorkouts(BuildContext context, WeightUnit unit) async {
    final result = await getIt<ShareWorkoutsCsvUseCase>()(unit);
    if (result case Err(:final failure) when context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      );
    }
  }

  Future<void> _showRestoreJsonSheet(BuildContext context) async {
    final controller = TextEditingController();
    final restored = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 16 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Restore JSON Backup',
                style: sheetContext.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText: '{"schema_version": 1, ...}',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () async {
                  final res = await getIt<RestoreJsonBackupUseCase>()(
                    controller.text,
                  );
                  if (!sheetContext.mounted) return;
                  switch (res) {
                    case Success(:final value):
                      Navigator.of(sheetContext).pop(value);
                    case Err(:final failure):
                      ScaffoldMessenger.of(sheetContext).showSnackBar(
                        SnackBar(content: Text(failure.message)),
                      );
                  }
                },
                icon: const Icon(Icons.restore_rounded),
                label: const Text('Restore'),
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();
    if (restored != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Restored $restored record(s).')),
      );
    }
  }

  Future<void> _showImportCsvSheet(BuildContext context) async {
    final controller = TextEditingController();
    final imported = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 16 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Import Workouts (Hevy CSV)',
                style: sheetContext.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Paste a 14-column Hevy CSV export below.',
                style: sheetContext.textTheme.bodySmall?.copyWith(
                  color: sheetContext.colors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText: 'title,start_time,end_time,...',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () async {
                  final res = await getIt<ImportWorkoutsCsvUseCase>()(
                    controller.text,
                  );
                  if (!sheetContext.mounted) return;
                  switch (res) {
                    case Success(:final value):
                      Navigator.of(sheetContext).pop(value);
                    case Err(:final failure):
                      ScaffoldMessenger.of(sheetContext).showSnackBar(
                        SnackBar(content: Text(failure.message)),
                      );
                  }
                },
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('Import CSV'),
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();
    if (imported != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imported $imported workout(s).')),
      );
    }
  }

  Future<void> _shareMeasurements(
    BuildContext context,
    UserPreferencesEntity prefs,
  ) async {
    final result = await getIt<ShareMeasurementsCsvUseCase>()(
      (weightUnit: prefs.weightUnit, lengthUnit: prefs.lengthUnit),
    );
    if (result case Err(:final failure) when context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final themeState = context.watch<ThemeCubit>().state;
    final prefs = context.watch<SettingsCubit>().state;
    final authUser = context.watch<AuthBloc>().state.user;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: EdgeInsets.all(spacing.md),
        children: [
          Text(
            l10n.accountSectionTitle,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: spacing.sm),
          Card(
            child: SemanticBox(
              identifier: TestKeys.accountButtonId,
              label: l10n.accountTitle,
              button: true,
              child: ListTile(
                key: TestKeys.accountButton,
                leading: const Icon(Icons.account_circle_outlined),
                title: Text(authUser?.displayName ?? l10n.accountTitle),
                subtitle: Text(
                  authUser?.email ?? l10n.accountSubtitleSignedOut,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => unawaited(context.push('/account')),
              ),
            ),
          ),
          SizedBox(height: spacing.lg),
          Text(
            l10n.themeSectionTitle,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: spacing.sm),
          Card(
            child: Padding(
              padding: EdgeInsets.all(spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.themeModeLabel, style: context.textTheme.labelLarge),
                  SizedBox(height: spacing.sm),
                  SemanticBox(
                    identifier: TestKeys.themeModeSegmentedId,
                    child: SegmentedButton<ThemeMode>(
                      key: TestKeys.themeModeSegmented,
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text(l10n.themeSystem),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text(l10n.themeLight),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text(l10n.themeDark),
                        ),
                      ],
                      selected: {themeState.themeMode},
                      onSelectionChanged: (s) =>
                          context.read<ThemeCubit>().setThemeMode(s.first),
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  Text(
                    l10n.themeSchemeLabel,
                    style: context.textTheme.labelLarge,
                  ),
                  SizedBox(height: spacing.sm),
                  DropdownButtonFormField<AppThemeId>(
                    initialValue: themeState.themeId,
                    items: [
                      DropdownMenuItem(
                        value: AppThemeId.athleticBlue,
                        child: Text(l10n.themeAthleticBlue),
                      ),
                      DropdownMenuItem(
                        value: AppThemeId.emeraldPulse,
                        child: Text(l10n.themeEmeraldPulse),
                      ),
                      DropdownMenuItem(
                        value: AppThemeId.highContrast,
                        child: Text(l10n.themeHighContrast),
                      ),
                    ],
                    onChanged: (id) {
                      if (id != null) {
                        unawaited(context.read<ThemeCubit>().setThemeId(id));
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: spacing.lg),
          Text(
            l10n.unitsSectionTitle,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: spacing.sm),
          Card(
            child: Padding(
              padding: EdgeInsets.all(spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.weightUnitLabel,
                    style: context.textTheme.labelLarge,
                  ),
                  SizedBox(height: spacing.sm),
                  SemanticBox(
                    identifier: TestKeys.weightUnitSegmentedId,
                    child: SegmentedButton<WeightUnit>(
                      key: TestKeys.weightUnitSegmented,
                      segments: const [
                        ButtonSegment(value: WeightUnit.kg, label: Text('kg')),
                        ButtonSegment(value: WeightUnit.lb, label: Text('lb')),
                      ],
                      selected: {prefs.weightUnit},
                      onSelectionChanged: (s) =>
                          context.read<SettingsCubit>().setWeightUnit(s.first),
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  Text(
                    l10n.lengthUnitLabel,
                    style: context.textTheme.labelLarge,
                  ),
                  SizedBox(height: spacing.sm),
                  SegmentedButton<LengthUnit>(
                    segments: const [
                      ButtonSegment(value: LengthUnit.cm, label: Text('cm')),
                      ButtonSegment(value: LengthUnit.inch, label: Text('in')),
                    ],
                    selected: {prefs.lengthUnit},
                    onSelectionChanged: (s) =>
                        context.read<SettingsCubit>().setLengthUnit(s.first),
                  ),
                  SizedBox(height: spacing.md),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.autoRestTimerLabel),
                    value: prefs.autoStartRestTimer,
                    onChanged: (enabled) => context
                        .read<SettingsCubit>()
                        .setAutoStartRestTimer(enabled: enabled),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.defaultRestLabel),
                      Text('${prefs.defaultRestSeconds}s'),
                    ],
                  ),
                  Slider(
                    value: prefs.defaultRestSeconds.toDouble(),
                    min: 30,
                    max: 300,
                    divisions: 18,
                    onChanged: (v) => context
                        .read<SettingsCubit>()
                        .setDefaultRestSeconds(v.round()),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: spacing.lg),
          Text(
            l10n.exportSectionTitle,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: spacing.sm),
          Card(
            child: Column(
              children: [
                SemanticBox(
                  identifier: TestKeys.exportWorkoutsCsvId,
                  label: l10n.exportWorkoutsCsv,
                  button: true,
                  child: ListTile(
                    key: TestKeys.exportWorkoutsCsv,
                    leading: const Icon(Icons.download_rounded),
                    title: Text(l10n.exportWorkoutsCsv),
                    subtitle: Text(l10n.exportPreviewSubtitle),
                    trailing: IconButton(
                      tooltip: l10n.exportCsvPreviewTitle,
                      icon: const Icon(Icons.visibility_outlined),
                      onPressed: () async {
                        final res =
                            await getIt<BuildWorkoutsCsvUseCase>()(prefs.weightUnit);
                        if (context.mounted) {
                          await _previewCsv(
                            context,
                            title: l10n.exportWorkoutsCsv,
                            result: res,
                          );
                        }
                      },
                    ),
                    onTap: () => unawaited(
                      _shareWorkouts(context, prefs.weightUnit),
                    ),
                  ),
                ),
                const Divider(height: 1),
                SemanticBox(
                  identifier: TestKeys.exportMeasurementsCsvId,
                  label: l10n.exportMeasurementsCsv,
                  button: true,
                  child: ListTile(
                    key: TestKeys.exportMeasurementsCsv,
                    leading: const Icon(Icons.straighten_rounded),
                    title: Text(l10n.exportMeasurementsCsv),
                    subtitle: Text(l10n.exportMeasurementsSubtitle),
                    trailing: IconButton(
                      tooltip: l10n.exportCsvPreviewTitle,
                      icon: const Icon(Icons.visibility_outlined),
                      onPressed: () async {
                        final res = await getIt<BuildMeasurementsCsvUseCase>()(
                          (
                            weightUnit: prefs.weightUnit,
                            lengthUnit: prefs.lengthUnit,
                          ),
                        );
                        if (context.mounted) {
                          await _previewCsv(
                            context,
                            title: l10n.exportMeasurementsCsv,
                            result: res,
                          );
                        }
                      },
                    ),
                    onTap: () => unawaited(_shareMeasurements(context, prefs)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.upload_file_rounded),
                  title: const Text('Import Workouts (CSV)'),
                  subtitle: const Text('Paste Hevy-compatible CSV export'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => unawaited(_showImportCsvSheet(context)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Full JSON Backup'),
                  subtitle: const Text('Preview & copy full local backup'),
                  trailing: const Icon(Icons.visibility_outlined),
                  onTap: () async {
                    final res = await getIt<BuildJsonBackupUseCase>()();
                    if (context.mounted) {
                      await _previewCsv(
                        context,
                        title: 'Full JSON Backup',
                        result: res,
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_rounded),
                  title: const Text('Restore JSON Backup'),
                  subtitle: const Text('Paste exported backup JSON'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => unawaited(_showRestoreJsonSheet(context)),
                ),
              ],
            ),
          ),
          if (appConfig.enableTalkerScreen) ...[
            SizedBox(height: spacing.lg),
            Text(
              l10n.diagnosticsSectionTitle,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: spacing.sm),
            Card(
              child: ListTile(
                leading: const Icon(Icons.bug_report_outlined),
                title: Text(l10n.openTalkerLogs),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TalkerScreen(talker: talker),
                  ),
                ),
              ),
            ),
          ],
          SizedBox(height: spacing.lg),
          Text(
            '${l10n.aboutSoloNotice} (${appConfig.flavor.name})',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

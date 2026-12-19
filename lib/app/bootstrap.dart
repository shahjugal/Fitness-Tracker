import 'dart:async';
import 'dart:ui';

import 'package:fitness_tracker/app/app.dart';
import 'package:fitness_tracker/app/config/app_config.dart';
import 'package:fitness_tracker/app/di/injection.dart';
import 'package:fitness_tracker/app/theme/cubit/theme_cubit.dart';
import 'package:fitness_tracker/core/experiments/experiment_service.dart';
import 'package:fitness_tracker/core/logging/crash_reporter.dart';
import 'package:fitness_tracker/core/metrics/metrics.dart';
import 'package:fitness_tracker/core/metrics/metrics_publisher.dart';
import 'package:fitness_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:talker_bloc_logger/talker_bloc_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

Future<void> bootstrap(Flavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env.${flavor.name}');
  final config = AppConfig.fromEnv(flavor);

  await getIt.reset();
  await configureDependencies(config: config);

  final talker = getIt<Talker>();
  final crashReporter = getIt<CrashReporter>();
  Metrics.configure(getIt<MetricsPublisher>());

  Bloc.observer = TalkerBlocObserver(
    talker: talker,
    settings: const TalkerBlocLoggerSettings(
      printEventFullData: false,
      printStateFullData: false,
    ),
  );

  FlutterError.onError = (details) {
    crashReporter.recordError(
      details.exception,
      details.stack,
      reason: details.context?.toDescription(),
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    crashReporter.recordError(error, stack, reason: 'PlatformDispatcher error');
    return true;
  };

  if (config.enableFirebaseExperiments) {
    await getIt<ExperimentService>().initialize();
  }
  await Future.wait([
    getIt<ThemeCubit>().load(),
    getIt<SettingsCubit>().load(),
  ]);

  runApp(FitnessTrackerApp(appConfig: config, talker: talker));
}

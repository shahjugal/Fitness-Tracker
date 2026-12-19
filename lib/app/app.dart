import 'package:fitness_tracker/app/config/app_config.dart';
import 'package:fitness_tracker/app/di/injection.dart';
import 'package:fitness_tracker/app/router/app_router.dart';
import 'package:fitness_tracker/app/theme/cubit/theme_cubit.dart';
import 'package:fitness_tracker/app/theme/theme_registry.dart';
import 'package:fitness_tracker/core/auth/presentation/bloc/auth_bloc.dart';
import 'package:fitness_tracker/features/body_measurements/presentation/bloc/body_measurements_bloc.dart';
import 'package:fitness_tracker/features/exercises/presentation/bloc/exercises_bloc.dart';
import 'package:fitness_tracker/features/history/presentation/bloc/history_bloc.dart';
import 'package:fitness_tracker/features/routines/presentation/bloc/routines_bloc.dart';
import 'package:fitness_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fitness_tracker/features/workout_log/presentation/bloc/active_workout_bloc.dart';
import 'package:fitness_tracker/features/workout_log/presentation/bloc/rest_timer_cubit.dart';
import 'package:fitness_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:talker_flutter/talker_flutter.dart';

class FitnessTrackerApp extends StatefulWidget {
  const FitnessTrackerApp({
    required this.appConfig,
    required this.talker,
    super.key,
  });

  final AppConfig appConfig;
  final Talker talker;

  @override
  State<FitnessTrackerApp> createState() => _FitnessTrackerAppState();
}

class _FitnessTrackerAppState extends State<FitnessTrackerApp> {
  late final GoRouter _router = createAppRouter(
    talker: widget.talker,
    appConfig: widget.appConfig,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<ThemeCubit>()),
        BlocProvider.value(value: getIt<SettingsCubit>()),
        BlocProvider.value(
          value: getIt<AuthBloc>()..add(const AuthEvent.started()),
        ),
        BlocProvider.value(
          value: getIt<ActiveWorkoutBloc>()
            ..add(const ActiveWorkoutEvent.started()),
        ),
        BlocProvider(create: (_) => getIt<RestTimerCubit>()),
        BlocProvider(
          create: (_) =>
              getIt<RoutinesBloc>()..add(const RoutinesEvent.started()),
        ),
        BlocProvider(
          create: (_) =>
              getIt<HistoryBloc>()..add(const HistoryEvent.started()),
        ),
        BlocProvider(
          create: (_) =>
              getIt<ExercisesBloc>()..add(const ExercisesEvent.started()),
        ),
        BlocProvider(
          create: (_) => getIt<BodyMeasurementsBloc>()
            ..add(const BodyMeasurementsEvent.started()),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp.router(
            title: 'Fitness Tracker',
            debugShowCheckedModeBanner: widget.appConfig.flavor != Flavor.prod,
            theme: ThemeRegistry.build(themeState.themeId, Brightness.light),
            darkTheme: ThemeRegistry.build(themeState.themeId, Brightness.dark),
            themeMode: themeState.themeMode,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}

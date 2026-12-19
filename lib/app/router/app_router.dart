import 'package:fitness_tracker/app/config/app_config.dart';
import 'package:fitness_tracker/app/di/injection.dart';
import 'package:fitness_tracker/app/router/app_scaffold_shell.dart';
import 'package:fitness_tracker/core/auth/presentation/pages/account_page.dart';
import 'package:fitness_tracker/core/experiments/experiment_service.dart';
import 'package:fitness_tracker/features/body_measurements/presentation/pages/body_measurements_page.dart';
import 'package:fitness_tracker/features/exercises/presentation/pages/exercise_detail_page.dart';
import 'package:fitness_tracker/features/exercises/presentation/pages/exercises_page.dart';
import 'package:fitness_tracker/features/history/presentation/pages/history_page.dart';
import 'package:fitness_tracker/features/history/presentation/pages/workout_detail_page.dart';
import 'package:fitness_tracker/features/routines/presentation/pages/routine_builder_page.dart';
import 'package:fitness_tracker/features/settings/presentation/pages/settings_page.dart';
import 'package:fitness_tracker/features/workout_log/presentation/pages/active_workout_page.dart';
import 'package:fitness_tracker/features/workout_log/presentation/pages/workout_hub_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talker_flutter/talker_flutter.dart';

GoRouter createAppRouter({
  required Talker talker,
  required AppConfig appConfig,
}) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/workout',
    observers: [TalkerRouteObserver(talker)],
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppScaffoldShell(
          navigationShell: navigationShell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/workout',
                builder: (context, state) => const WorkoutHubPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/exercises',
                builder: (context, state) => const ExercisesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/body',
                builder: (context, state) => const BodyMeasurementsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/workout/active',
        builder: (context, state) => ActiveWorkoutPage(
          experimentService: getIt<ExperimentService>(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/routines/:id',
        builder: (context, state) => RoutineBuilderPage(
          routineId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/history/:id',
        builder: (context, state) => WorkoutDetailPage(
          workoutId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/exercises/:id',
        builder: (context, state) => ExerciseDetailPage(
          exerciseId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/settings',
        builder: (context, state) => SettingsPage(
          appConfig: appConfig,
          talker: talker,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/account',
        builder: (context, state) => const AccountPage(),
      ),
    ],
  );
}

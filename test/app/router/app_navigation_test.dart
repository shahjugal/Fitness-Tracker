import 'package:fitness_tracker/app/app.dart';
import 'package:fitness_tracker/app/config/app_config.dart';
import 'package:fitness_tracker/app/di/injection.dart';
import 'package:fitness_tracker/app/theme/cubit/theme_cubit.dart';
import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:fitness_tracker/features/history/presentation/pages/history_page.dart';
import 'package:fitness_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talker_flutter/talker_flutter.dart';

void main() {
  setUp(() async {
    await getIt.reset();
    const config = AppConfig(
      flavor: Flavor.mock,
      baseUrl: '',
      connectTimeoutMs: 15000,
      receiveTimeoutMs: 15000,
      enableTalkerScreen: true,
      enableFirebaseExperiments: false,
    );
    await configureDependencies(config: config);
    await getIt<ThemeCubit>().load();
    await getIt<SettingsCubit>().load();
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpApp(WidgetTester tester, {Size size = const Size(412, 915)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FitnessTrackerApp(
        appConfig: getIt<AppConfig>(),
        talker: getIt<Talker>(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('bottom navigation bar switches cleanly across all 4 tabs', (
    tester,
  ) async {
    await pumpApp(tester);

    // Starts on Workout tab
    expect(find.byKey(TestKeys.startEmptyWorkout), findsOneWidget);
    expect(find.text('Push Day'), findsOneWidget);

    // History tab
    await tester.tap(find.byKey(TestKeys.navHistory));
    await tester.pumpAndSettle();
    expect(find.text('Weekly Volume (8 Weeks)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Personal Records'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(HistoryPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Personal Records'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );

    // Exercises tab + search
    await tester.tap(find.byKey(TestKeys.navExercises));
    await tester.pumpAndSettle();
    expect(find.byKey(TestKeys.exerciseSearchField), findsOneWidget);
    await tester.enterText(find.byKey(TestKeys.exerciseSearchField), 'Bench');
    await tester.pumpAndSettle();
    expect(find.text('Bench Press (Barbell)'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );

    // Body tab + log measurement
    await tester.tap(find.byKey(TestKeys.navBody));
    await tester.pumpAndSettle();
    expect(find.byKey(TestKeys.addMeasurement), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );
    await tester.tap(find.byKey(TestKeys.addMeasurement));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(TestKeys.measurementWeightField), '75.5');
    await tester.tap(find.byKey(TestKeys.saveMeasurement));
    await tester.pumpAndSettle();
    expect(find.text('75.5 kg'), findsWidgets);

    // Back to Workout tab
    await tester.tap(find.byKey(TestKeys.navWorkout));
    await tester.pumpAndSettle();
    expect(find.byKey(TestKeys.startEmptyWorkout), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
  });

  testWidgets('switching tabs works on NavigationRail tablet viewport too', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(900, 800));
    expect(find.byType(NavigationRail), findsOneWidget);

    await tester.tap(find.byKey(TestKeys.navHistory));
    await tester.pumpAndSettle();
    expect(find.text('Weekly Volume (8 Weeks)'), findsOneWidget);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex,
      1,
    );
  });

  testWidgets('start Push Day, finish workout, and see it in History', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(TestKeys.routineStart('routine_push')));
    await tester.pumpAndSettle();
    expect(find.byKey(TestKeys.activeFinishWorkout), findsOneWidget);

    await tester.tap(find.byKey(TestKeys.activeFinishWorkout));
    await tester.pumpAndSettle();
    expect(find.byKey(TestKeys.startEmptyWorkout), findsOneWidget);

    await tester.tap(find.byKey(TestKeys.navHistory));
    await tester.pumpAndSettle();
    expect(find.text('Weekly Volume (8 Weeks)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Personal Records'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(HistoryPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.drag(
      find
          .descendant(
            of: find.byType(HistoryPage),
            matching: find.byType(Scrollable),
          )
          .first,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(find.text('Push Day'), findsWidgets);
  });

  testWidgets('opens Settings and displays Hevy-compatible CSV export preview', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(TestKeys.settingsButton));
    await tester.pumpAndSettle();

    final exportTile = find.byKey(TestKeys.exportWorkoutsCsv);
    await tester.scrollUntilVisible(exportTile, 250);
    expect(exportTile, findsOneWidget);

    await tester.tap(find.byTooltip('CSV Export Preview').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('title,start_time,end_time'), findsOneWidget);
    expect(find.text('Copy CSV'), findsOneWidget);
  });

  testWidgets('account flow: sign up, sync, and sign out via Settings', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(TestKeys.settingsButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(TestKeys.accountButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(TestKeys.accountGuest));
    await tester.pumpAndSettle();
    expect(find.text('Local Athlete'), findsOneWidget);

    await tester.tap(find.byKey(TestKeys.accountSyncNow));
    await tester.pumpAndSettle();
    expect(find.text('Cloud sync complete.'), findsOneWidget);

    await tester.tap(find.byKey(TestKeys.accountSignOut));
    await tester.pumpAndSettle();
    expect(find.byKey(TestKeys.accountGuest), findsOneWidget);
  });
}

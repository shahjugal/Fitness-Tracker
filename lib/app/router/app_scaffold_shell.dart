import 'package:fitness_tracker/app/adaptive/adaptive_builder.dart';
import 'package:fitness_tracker/core/constants/test_keys.dart';
import 'package:fitness_tracker/core/widgets/semantic_box.dart';
import 'package:fitness_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppScaffoldShell extends StatelessWidget {
  const AppScaffoldShell({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  void _onSelect(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destinations = [
      (
        id: TestKeys.navWorkoutId,
        key: TestKeys.navWorkout,
        label: l10n.tabWorkout,
        icon: Icons.fitness_center_outlined,
        selectedIcon: Icons.fitness_center_rounded,
      ),
      (
        id: TestKeys.navHistoryId,
        key: TestKeys.navHistory,
        label: l10n.tabHistory,
        icon: Icons.history_outlined,
        selectedIcon: Icons.history_rounded,
      ),
      (
        id: TestKeys.navExercisesId,
        key: TestKeys.navExercises,
        label: l10n.tabExercises,
        icon: Icons.search_outlined,
        selectedIcon: Icons.search_rounded,
      ),
      (
        id: TestKeys.navBodyId,
        key: TestKeys.navBody,
        label: l10n.tabBody,
        icon: Icons.monitor_weight_outlined,
        selectedIcon: Icons.monitor_weight_rounded,
      ),
    ];

    return AdaptiveBuilder(
      builder: (context, shell) {
        if (shell.usesRail) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _onSelect,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final d in destinations)
                NavigationRailDestination(
                  icon: SemanticBox(
                    identifier: d.id,
                    label: d.label,
                    button: true,
                    child: Icon(d.icon, key: d.key),
                  ),
                  selectedIcon: SemanticBox(
                    identifier: d.id,
                    label: d.label,
                    button: true,
                    child: Icon(d.selectedIcon, key: d.key),
                  ),
                  label: Text(d.label),
                ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }

        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onSelect,
            destinations: [
              for (final d in destinations)
                NavigationDestination(
                  key: d.key,
                  icon: SemanticBox(
                    identifier: d.id,
                    label: d.label,
                    button: true,
                    child: Icon(d.icon),
                  ),
                  selectedIcon: SemanticBox(
                    identifier: d.id,
                    label: d.label,
                    button: true,
                    child: Icon(d.selectedIcon),
                  ),
                  label: d.label,
                ),
            ],
          ),
        );
      },
    );
  }
}

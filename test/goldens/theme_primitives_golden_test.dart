import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:fitness_tracker/app/theme/app_theme_id.dart';
import 'package:fitness_tracker/app/theme/theme_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Theme primitives goldens', () {
    unawaited(
      goldenTest(
        'renders cards and buttons across light, dark, and high contrast',
        fileName: 'theme_primitives',
        builder: () => GoldenTestGroup(
          scenarioConstraints: const BoxConstraints(maxWidth: 320),
          children: [
            for (final combo in [
              (
                name: 'Athletic Light',
                id: AppThemeId.athleticBlue,
                b: Brightness.light,
              ),
              (
                name: 'Athletic Dark',
                id: AppThemeId.athleticBlue,
                b: Brightness.dark,
              ),
              (
                name: 'Emerald Light',
                id: AppThemeId.emeraldPulse,
                b: Brightness.light,
              ),
              (
                name: 'High Contrast Dark',
                id: AppThemeId.highContrast,
                b: Brightness.dark,
              ),
            ])
              GoldenTestScenario(
                name: combo.name,
                child: Theme(
                  data: ThemeRegistry.build(combo.id, combo.b),
                  child: Builder(
                    builder: (context) => Container(
                      padding: const EdgeInsets.all(16),
                      color: Theme.of(context).colorScheme.surface,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Push Day',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () {},
                                child: const Text('Start'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  });
}

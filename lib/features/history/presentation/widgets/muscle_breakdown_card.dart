import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:flutter/material.dart';

class MuscleBreakdownCard extends StatelessWidget {
  const MuscleBreakdownCard({
    required this.setsByMuscle,
    super.key,
  });

  final Map<MuscleGroup, double> setsByMuscle;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    if (setsByMuscle.isEmpty) {
      return Card(
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Text(
            'Log working sets this week to see muscle volume distribution.',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ),
      );
    }

    final maxSets = setsByMuscle.values.fold<double>(
      1,
      (prev, curr) => curr > prev ? curr : prev,
    );

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weekly Sets by Muscle (Last 7 Days)',
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: spacing.sm + 4),
            for (final entry in setsByMuscle.entries.take(8))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 96,
                      child: Text(
                        entry.key.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelMedium,
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: (entry.value / maxSets).clamp(0.0, 1.0),
                          minHeight: 10,
                          backgroundColor:
                              context.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 34,
                      child: Text(
                        entry.value == entry.value.roundToDouble()
                            ? entry.value.toStringAsFixed(0)
                            : entry.value.toStringAsFixed(1),
                        textAlign: TextAlign.end,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

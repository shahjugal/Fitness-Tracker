import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/gym_calculators.dart';
import 'package:flutter/material.dart';

class CalculatorsSheet extends StatefulWidget {
  const CalculatorsSheet({
    required this.unit,
    this.initialWeightKg,
    this.onInsertWarmUpsKg,
    super.key,
  });

  final WeightUnit unit;
  final double? initialWeightKg;
  final ValueChanged<List<WarmUpSetRecommendation>>? onInsertWarmUpsKg;

  @override
  State<CalculatorsSheet> createState() => _CalculatorsSheetState();
}

class _CalculatorsSheetState extends State<CalculatorsSheet> {
  late final TextEditingController _targetController;
  late final TextEditingController _barController;
  late final TextEditingController _repsController;

  @override
  void initState() {
    super.initState();
    final defaultWeight = widget.initialWeightKg == null
        ? (widget.unit == WeightUnit.kg ? 80.0 : 185.0)
        : widget.unit.fromKg(widget.initialWeightKg ?? 0);
    _targetController = TextEditingController(
      text: defaultWeight.toStringAsFixed(
        defaultWeight == defaultWeight.roundToDouble() ? 0 : 1,
      ),
    );
    _barController = TextEditingController(
      text: widget.unit == WeightUnit.kg ? '20' : '45',
    );
    _repsController = TextEditingController(text: '5');
  }

  @override
  void dispose() {
    _targetController.dispose();
    _barController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = double.tryParse(_targetController.text.trim()) ?? 0;
    final bar = double.tryParse(_barController.text.trim());
    final reps = int.tryParse(_repsController.text.trim()) ?? 1;
    final plates = PlateCalculator.calculate(
      targetWeight: target,
      unit: widget.unit,
      barWeight: bar,
    );
    final warmUps = WarmUpCalculator.generate(
      workingWeight: target,
      unit: widget.unit,
      barWeight: bar,
    );
    final epley = OneRmCalculator.epley(weight: target, reps: reps);
    final brzycki = OneRmCalculator.brzycki(weight: target, reps: reps);
    final unitLabel = widget.unit.label;
    final spacing = context.spacing;

    return DefaultTabController(
      length: 3,
      child: SizedBox(
        height: 460,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Plates'),
                Tab(text: 'Warm-Up'),
                Tab(text: '1RM'),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(spacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _targetController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Target ($unitLabel)',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(width: spacing.sm),
                  Expanded(
                    child: TextField(
                      controller: _barController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Bar ($unitLabel)',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Plates tab
                  ListView(
                    padding: EdgeInsets.symmetric(horizontal: spacing.md),
                    children: [
                      Text(
                        'Per side (achieved: ${plates.achievedWeight} $unitLabel)',
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: spacing.sm),
                      if (plates.platesPerSide.isEmpty)
                        Text(
                          'Empty bar only.',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.colors.textMuted,
                          ),
                        )
                      else
                        Wrap(
                          spacing: spacing.sm,
                          runSpacing: spacing.sm,
                          children: [
                            for (final entry in plates.platesPerSide.entries)
                              Chip(
                                label: Text(
                                  '${entry.value} × ${entry.key == entry.key.roundToDouble() ? entry.key.toStringAsFixed(0) : entry.key} $unitLabel',
                                ),
                              ),
                          ],
                        ),
                      if (plates.remainder > 0) ...[
                        SizedBox(height: spacing.sm),
                        Text(
                          'Remainder not loadable: ${plates.remainder} $unitLabel',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colors.warning,
                          ),
                        ),
                      ],
                    ],
                  ),
                  // Warm-up tab
                  ListView(
                    padding: EdgeInsets.symmetric(horizontal: spacing.md),
                    children: [
                      for (final w in warmUps)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text('${w.weight} $unitLabel × ${w.reps}'),
                          trailing: Text(
                            w.percentOfWorking == 0
                                ? 'Bar'
                                : '${w.percentOfWorking}%',
                            style: context.textTheme.labelMedium?.copyWith(
                              color: context.colors.textMuted,
                            ),
                          ),
                        ),
                      if (widget.onInsertWarmUpsKg != null &&
                          warmUps.isNotEmpty) ...[
                        SizedBox(height: spacing.sm),
                        FilledButton.icon(
                          onPressed: () {
                            final converted = [
                              for (final w in warmUps)
                                WarmUpSetRecommendation(
                                  weight: widget.unit.toKg(w.weight),
                                  reps: w.reps,
                                  percentOfWorking: w.percentOfWorking,
                                ),
                            ];
                            widget.onInsertWarmUpsKg?.call(converted);
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.playlist_add_rounded),
                          label: const Text('Insert Warm-Up Sets'),
                        ),
                      ],
                    ],
                  ),
                  // 1RM tab
                  ListView(
                    padding: EdgeInsets.symmetric(horizontal: spacing.md),
                    children: [
                      TextField(
                        controller: _repsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Reps'),
                        onChanged: (_) => setState(() {}),
                      ),
                      SizedBox(height: spacing.md),
                      Text(
                        'Epley Est. 1RM: ${epley.toStringAsFixed(1)} $unitLabel',
                        style: context.textTheme.titleMedium?.copyWith(
                          color: context.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Brzycki Est. 1RM: ${brzycki.toStringAsFixed(1)} $unitLabel',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                      SizedBox(height: spacing.sm),
                      for (final row in OneRmCalculator.repTable(epley))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${row.reps} RM (${row.percent}%)'),
                              Text(
                                '${row.weight} $unitLabel',
                                style: context.textTheme.labelLarge,
                              ),
                            ],
                          ),
                        ),
                    ],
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

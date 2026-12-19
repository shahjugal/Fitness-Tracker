import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:fitness_tracker/features/history/domain/services/analytics_calculator.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ConsistencyCalendarCard extends StatefulWidget {
  const ConsistencyCalendarCard({
    required this.stats,
    super.key,
  });

  final StreakStats stats;

  @override
  State<ConsistencyCalendarCard> createState() =>
      _ConsistencyCalendarCardState();
}

class _ConsistencyCalendarCardState extends State<ConsistencyCalendarCard> {
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final scheme = context.colorScheme;
    final daysInMonth =
        DateUtils.getDaysInMonth(_visibleMonth.year, _visibleMonth.month);
    final firstWeekday = DateTime(_visibleMonth.year, _visibleMonth.month).weekday;
    final leadingBlanks = firstWeekday - 1;
    final totalCells = leadingBlanks + daysInMonth;
    const weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat('MMMM yyyy').format(_visibleMonth),
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Previous month',
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => setState(() {
                    _visibleMonth =
                        DateTime(_visibleMonth.year, _visibleMonth.month - 1);
                  }),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Next month',
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () => setState(() {
                    _visibleMonth =
                        DateTime(_visibleMonth.year, _visibleMonth.month + 1);
                  }),
                ),
              ],
            ),
            SizedBox(height: spacing.xs),
            Wrap(
              spacing: spacing.sm,
              children: [
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: Icon(
                    Icons.local_fire_department_rounded,
                    size: 16,
                    color: context.colors.warning,
                  ),
                  label: Text('${widget.stats.currentWeekStreak}w streak'),
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text('Best: ${widget.stats.bestWeekStreak}w'),
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text('${widget.stats.workoutsThisMonth} this month'),
                ),
              ],
            ),
            SizedBox(height: spacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final label in weekdayLabels)
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: spacing.xs),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: totalCells,
              itemBuilder: (context, index) {
                if (index < leadingBlanks) return const SizedBox.shrink();
                final day = index - leadingBlanks + 1;
                final date =
                    DateTime(_visibleMonth.year, _visibleMonth.month, day);
                final trained = widget.stats.activeDays.contains(date);
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: trained
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: trained
                            ? scheme.onPrimary
                            : context.colors.textMuted,
                        fontWeight: trained ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

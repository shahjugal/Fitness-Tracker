import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:flutter/material.dart';

final class BarChartDatum {
  const BarChartDatum({required this.label, required this.value});
  final String label;
  final double value;
}

class SimpleBarChart extends StatelessWidget {
  const SimpleBarChart({
    required this.data,
    this.height = 148,
    super.key,
  });

  final List<BarChartDatum> data;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final tokens = context.colors;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _BarChartPainter(
          data: data,
          barColor: scheme.primary,
          trackColor: scheme.surfaceContainerHighest,
          labelColor: tokens.textMuted,
          labelStyle: context.textTheme.labelSmall ?? const TextStyle(),
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({
    required this.data,
    required this.barColor,
    required this.trackColor,
    required this.labelColor,
    required this.labelStyle,
  });

  final List<BarChartDatum> data;
  final Color barColor;
  final Color trackColor;
  final Color labelColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    const bottomReserved = 24.0;
    const topPadding = 8.0;
    final chartHeight = (size.height - bottomReserved - topPadding).clamp(0.0, size.height);
    var maxValue = 0.0;
    for (final d in data) {
      if (d.value > maxValue) maxValue = d.value;
    }
    final slotWidth = size.width / data.length;
    final barWidth = (slotWidth * 0.56).clamp(8.0, 28.0);
    final trackPaint = Paint()..color = trackColor;
    final barPaint = Paint()..color = barColor;

    for (var i = 0; i < data.length; i++) {
      final datum = data[i];
      final centerX = slotWidth * i + slotWidth / 2;
      final left = centerX - barWidth / 2;
      final trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, topPadding, barWidth, chartHeight),
        const Radius.circular(6),
      );
      canvas.drawRRect(trackRect, trackPaint);

      final ratio = maxValue <= 0 ? 0.0 : (datum.value / maxValue).clamp(0.0, 1.0);
      if (ratio > 0) {
        final barHeight = (chartHeight * ratio).clamp(4.0, chartHeight);
        final barRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            left,
            topPadding + chartHeight - barHeight,
            barWidth,
            barHeight,
          ),
          const Radius.circular(6),
        );
        canvas.drawRRect(barRect, barPaint);
      }

      final tp = TextPainter(
        text: TextSpan(
          text: datum.label,
          style: labelStyle.copyWith(color: labelColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: slotWidth);
      tp.paint(canvas, Offset(centerX - tp.width / 2, size.height - tp.height));
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.barColor != barColor;
}

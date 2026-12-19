import 'package:fitness_tracker/app/theme/tokens/theme_context_x.dart';
import 'package:flutter/material.dart';

final class LineChartDatum {
  const LineChartDatum({required this.label, required this.value});
  final String label;
  final double value;
}

class SimpleLineChart extends StatelessWidget {
  const SimpleLineChart({
    required this.data,
    this.height = 170,
    super.key,
  });

  final List<LineChartDatum> data;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final tokens = context.colors;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _LineChartPainter(
          data: data,
          lineColor: scheme.primary,
          fillColor: scheme.primary.withValues(alpha: 0.14),
          gridColor: tokens.border,
          labelColor: tokens.textMuted,
          labelStyle: context.textTheme.labelSmall ?? const TextStyle(),
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter({
    required this.data,
    required this.lineColor,
    required this.fillColor,
    required this.gridColor,
    required this.labelColor,
    required this.labelStyle,
  });

  final List<LineChartDatum> data;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;
  final Color labelColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    const leftPad = 8.0;
    const rightPad = 8.0;
    const topPad = 12.0;
    const bottomPad = 24.0;
    final w = (size.width - leftPad - rightPad).clamp(1.0, size.width);
    final h = (size.height - topPad - bottomPad).clamp(1.0, size.height);

    var minV = data.first.value;
    var maxV = data.first.value;
    for (final d in data) {
      if (d.value < minV) minV = d.value;
      if (d.value > maxV) maxV = d.value;
    }
    final range = (maxV - minV) == 0 ? 1.0 : (maxV - minV);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = topPad + (h / 2) * i;
      canvas.drawLine(Offset(leftPad, y), Offset(size.width - rightPad, y), gridPaint);
    }

    final points = <Offset>[];
    for (var i = 0; i < data.length; i++) {
      final x = data.length == 1
          ? leftPad + w / 2
          : leftPad + (w * i / (data.length - 1));
      final normalized = (data[i].value - minV) / range;
      final y = topPad + h - (normalized * h);
      points.add(Offset(x, y));
    }

    if (points.length >= 2) {
      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        linePath.lineTo(points[i].dx, points[i].dy);
      }
      final fillPath = Path.from(linePath)
        ..lineTo(points.last.dx, topPad + h)
        ..lineTo(points.first.dx, topPad + h)
        ..close();
      canvas
        ..drawPath(fillPath, Paint()..color = fillColor)
        ..drawPath(
          linePath,
          Paint()
            ..color = lineColor
            ..strokeWidth = 2.5
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
    }

    final dotPaint = Paint()..color = lineColor;
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 4, dotPaint);
      if (i == 0 || i == points.length - 1 || i == points.length ~/ 2) {
        final tp = TextPainter(
          text: TextSpan(
            text: data[i].label,
            style: labelStyle.copyWith(color: labelColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final dx = (points[i].dx - tp.width / 2)
            .clamp(0.0, (size.width - tp.width).clamp(0.0, size.width));
        tp.paint(canvas, Offset(dx, size.height - tp.height));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.lineColor != lineColor;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'progress_visualization_model.dart';

/// Accessible, static native Flutter line chart plotting strictly M4-comparable
/// chronological observations for a single activity & metric unit.
class TrendLineChart extends StatelessWidget {
  const TrendLineChart({
    super.key,
    required this.points,
    required this.unit,
    required this.semanticSummary,
    required this.formatTick,
    required this.selectedIndex,
    required this.onSelectPoint,
  });

  final List<ProgressChartPoint> points;
  final String unit;
  final String semanticSummary;
  final String Function(double) formatTick;
  final int selectedIndex;
  final ValueChanged<int> onSelectPoint;

  ({double minY, double maxY}) _computeBounds() {
    if (unit == '%' || unit == 'index_0_100') {
      return (minY: 0.0, maxY: 100.0);
    }

    var rawMin = points.first.value;
    var rawMax = points.first.value;
    for (final p in points) {
      if (p.value < rawMin) rawMin = p.value;
      if (p.value > rawMax) rawMax = p.value;
    }

    if (unit == 'trials') {
      final hi = math.max(4.0, (rawMax + 1).ceilToDouble());
      return (minY: 0.0, maxY: hi);
    }

    if ((rawMax - rawMin).abs() < 1e-6) {
      final pad = math.max(50.0, (rawMax.abs() * 0.25).ceilToDouble());
      final lo = rawMin >= 0 ? math.max(0.0, rawMin - pad) : rawMin - pad;
      return (minY: lo, maxY: rawMax + pad);
    }

    final span = rawMax - rawMin;
    final pad = math.max(10.0, (span * 0.2).ceilToDouble());
    final lo = rawMin >= 0 ? math.max(0.0, rawMin - pad) : rawMin - pad;
    final hi = rawMax + pad;
    return (minY: lo, maxY: hi <= lo ? lo + 10.0 : hi);
  }

  @override
  Widget build(BuildContext context) {
    assert(points.length >= 2, 'TrendLineChart requires at least 2 points.');
    final theme = Theme.of(context);
    final bounds = _computeBounds();
    final midY = (bounds.minY + bounds.maxY) / 2.0;

    return Semantics(
      label: semanticSummary,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: LayoutBuilder(
          builder: (context, constraints) {
            const chartHeight = 196.0;
            const yAxisWidth = 54.0;
            final plotWidth = math.max(140.0, constraints.maxWidth - yAxisWidth);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: chartHeight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: yAxisWidth,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            right: 8,
                            top: 8,
                            bottom: 8,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatTick(bounds.maxY),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: YaadashtColors.textSecondary,
                                ),
                              ),
                              Text(
                                formatTick(midY),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: YaadashtColors.textSecondary,
                                ),
                              ),
                              Text(
                                formatTick(bounds.minY),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: YaadashtColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (details) {
                            final dx = details.localPosition.dx;
                            final idx = _nearestIndexForX(
                              dx: dx,
                              width: plotWidth,
                              count: points.length,
                            );
                            onSelectPoint(idx);
                          },
                          child: CustomPaint(
                            painter: _TrendCanvasPainter(
                              points: points,
                              minY: bounds.minY,
                              maxY: bounds.maxY,
                              selectedIndex: selectedIndex,
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: yAxisWidth),
                  child: _XAxisLabelsRow(
                    points: points,
                    selectedIndex: selectedIndex,
                    onSelectPoint: onSelectPoint,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static int _nearestIndexForX({
    required double dx,
    required double width,
    required int count,
  }) {
    if (count <= 1) return 0;
    const hPad = 14.0;
    final usableW = math.max(1.0, width - hPad * 2);
    final step = usableW / (count - 1);
    final rawIdx = ((dx - hPad) / step).round();
    return rawIdx.clamp(0, count - 1);
  }
}

class _XAxisLabelsRow extends StatelessWidget {
  const _XAxisLabelsRow({
    required this.points,
    required this.selectedIndex,
    required this.onSelectPoint,
  });

  final List<ProgressChartPoint> points;
  final int selectedIndex;
  final ValueChanged<int> onSelectPoint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Avoid label collisions when many sessions exist by showing endpoints + evenly spaced ticks.
    final indicesToShow = <int>{0, points.length - 1};
    if (points.length <= 5) {
      for (var i = 0; i < points.length; i++) {
        indicesToShow.add(i);
      }
    } else {
      indicesToShow.add((points.length - 1) ~/ 2);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < points.length; i++)
          if (indicesToShow.contains(i))
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => onSelectPoint(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'S${points[i].sequenceNumber}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight:
                            i == selectedIndex
                                ? FontWeight.w700
                                : FontWeight.w500,
                        color:
                            i == selectedIndex
                                ? YaadashtColors.primaryDark
                                : YaadashtColors.textSecondary,
                      ),
                    ),
                    Text(
                      points[i].shortDateLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: YaadashtColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _TrendCanvasPainter extends CustomPainter {
  const _TrendCanvasPainter({
    required this.points,
    required this.minY,
    required this.maxY,
    required this.selectedIndex,
  });

  final List<ProgressChartPoint> points;
  final double minY;
  final double maxY;
  final int selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    const hPad = 14.0;
    const vPad = 14.0;
    final usableW = math.max(1.0, size.width - hPad * 2);
    final usableH = math.max(1.0, size.height - vPad * 2);
    final ySpan = math.max(1e-6, maxY - minY);

    // Subtle horizontal gridlines (top, mid, bottom)
    final gridPaint =
        Paint()
          ..color = YaadashtColors.border
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;

    for (final frac in const [0.0, 0.5, 1.0]) {
      final y = vPad + usableH * frac;
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), gridPaint);
    }

    Offset coordFor(int idx) {
      final x =
          points.length == 1
              ? hPad + usableW / 2
              : hPad + (usableW * idx / (points.length - 1));
      final norm = ((points[idx].value - minY) / ySpan).clamp(0.0, 1.0);
      final y = vPad + usableH * (1.0 - norm);
      return Offset(x, y);
    }

    final coords = List<Offset>.generate(points.length, coordFor);

    // Connecting trend path
    final linePaint =
        Paint()
          ..color = YaadashtColors.primary
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;

    final path = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (var i = 1; i < coords.length; i++) {
      path.lineTo(coords[i].dx, coords[i].dy);
    }
    canvas.drawPath(path, linePaint);

    // Point markers using distinct shapes (circle vs outlined diamond)
    for (var i = 0; i < coords.length; i++) {
      final c = coords[i];
      final p = points[i];
      final isSelected = i == selectedIndex;

      if (isSelected) {
        canvas.drawCircle(
          c,
          12,
          Paint()..color = YaadashtColors.primary.withValues(alpha: 0.2),
        );
      }

      if (p.hasWarnings || p.assistedByCaregiver) {
        // Distinct diamond shape for assisted / caveat-flagged observations
        const r = 7.0;
        final diamond =
            Path()
              ..moveTo(c.dx, c.dy - r)
              ..lineTo(c.dx + r, c.dy)
              ..lineTo(c.dx, c.dy + r)
              ..lineTo(c.dx - r, c.dy)
              ..close();
        canvas.drawPath(diamond, Paint()..color = Colors.white);
        canvas.drawPath(
          diamond,
          Paint()
            ..color = YaadashtColors.warningText
            ..style = PaintingStyle.stroke
            ..strokeWidth = isSelected ? 2.8 : 2.2,
        );
      } else {
        // Solid circle marker for valid unflagged independent observations
        canvas.drawCircle(
          c,
          isSelected ? 7.0 : 5.5,
          Paint()..color = YaadashtColors.primaryDark,
        );
        canvas.drawCircle(
          c,
          isSelected ? 7.0 : 5.5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 6.0;
    const gap = 5.0;
    var x = a.dx;
    while (x < b.dx) {
      final nextX = math.min(x + dash, b.dx);
      canvas.drawLine(Offset(x, a.dy), Offset(nextX, a.dy), paint);
      x = nextX + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _TrendCanvasPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.minY != minY ||
        oldDelegate.maxY != maxY ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}

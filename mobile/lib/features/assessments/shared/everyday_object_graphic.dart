import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import 'assessment_models.dart';

/// Renders unmistakable, high-contrast custom vector illustrations for the
/// eight [EverydayObject] stimuli tailored for Pakistani older adults
/// (e.g., teacup on saucer, traditional lantern/chiragh, single spoon, apple).
class EverydayObjectGraphic extends StatelessWidget {
  const EverydayObjectGraphic({
    super.key,
    required this.object,
    this.size = 44,
    this.primaryColor = YaadashtColors.primary,
  });

  final EverydayObject object;
  final double size;
  final Color primaryColor;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _EverydayObjectPainter(
            object: object,
            primaryColor: primaryColor,
          ),
        ),
      ),
    );
  }
}

class _EverydayObjectPainter extends CustomPainter {
  const _EverydayObjectPainter({
    required this.object,
    required this.primaryColor,
  });

  final EverydayObject object;
  final Color primaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final stroke =
        Paint()
          ..color = primaryColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2.2, s * 0.065)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    final darkStroke =
        Paint()
          ..color = YaadashtColors.primaryDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2.0, s * 0.055)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    final softFill =
        Paint()
          ..color = primaryColor.withValues(alpha: 0.16)
          ..style = PaintingStyle.fill;

    switch (object) {
      case EverydayObject.cup:
        _paintChaiCup(canvas, s, stroke, darkStroke, softFill);
      case EverydayObject.key:
        _paintKey(canvas, s, stroke, darkStroke, softFill);
      case EverydayObject.book:
        _paintBook(canvas, s, stroke, darkStroke, softFill);
      case EverydayObject.lamp:
        _paintLantern(canvas, s, stroke, darkStroke, softFill);
      case EverydayObject.clock:
        _paintClock(canvas, s, stroke, darkStroke, softFill);
      case EverydayObject.apple:
        _paintApple(canvas, s, stroke, darkStroke, softFill);
      case EverydayObject.spoon:
        _paintSpoon(canvas, s, stroke, darkStroke, softFill);
      case EverydayObject.umbrella:
        _paintUmbrella(canvas, s, stroke, darkStroke, softFill);
    }
  }

  void _paintChaiCup(
    Canvas canvas,
    double s,
    Paint stroke,
    Paint darkStroke,
    Paint softFill,
  ) {
    // Steam wisps
    final steam1 =
        Path()
          ..moveTo(s * 0.36, s * 0.28)
          ..quadraticBezierTo(s * 0.31, s * 0.20, s * 0.37, s * 0.13);
    final steam2 =
        Path()
          ..moveTo(s * 0.50, s * 0.26)
          ..quadraticBezierTo(s * 0.55, s * 0.18, s * 0.49, s * 0.11);
    canvas.drawPath(steam1, darkStroke..strokeWidth = s * 0.045);
    canvas.drawPath(steam2, darkStroke);

    // Cup bowl (teacup / chai piyali)
    final cupPath =
        Path()
          ..moveTo(s * 0.20, s * 0.38)
          ..lineTo(s * 0.68, s * 0.38)
          ..cubicTo(s * 0.68, s * 0.68, s * 0.56, s * 0.74, s * 0.44, s * 0.74)
          ..cubicTo(s * 0.32, s * 0.74, s * 0.20, s * 0.68, s * 0.20, s * 0.38)
          ..close();
    final chaiFill =
        Paint()
          ..color = const Color(0xFFB45309).withValues(alpha: 0.26)
          ..style = PaintingStyle.fill;
    canvas.drawPath(cupPath, chaiFill);
    canvas.drawPath(cupPath, stroke);

    // Cup handle
    final handle =
        Path()
          ..moveTo(s * 0.68, s * 0.43)
          ..cubicTo(s * 0.85, s * 0.42, s * 0.85, s * 0.64, s * 0.65, s * 0.62);
    canvas.drawPath(handle, stroke);

    // Saucer base
    final saucer =
        Path()
          ..moveTo(s * 0.12, s * 0.79)
          ..quadraticBezierTo(s * 0.44, s * 0.87, s * 0.76, s * 0.79);
    canvas.drawPath(saucer, stroke);
  }

  void _paintKey(
    Canvas canvas,
    double s,
    Paint stroke,
    Paint darkStroke,
    Paint softFill,
  ) {
    final bowCenter = Offset(s * 0.28, s * 0.50);
    final bowRadius = s * 0.17;
    canvas.drawCircle(bowCenter, bowRadius, softFill);
    canvas.drawCircle(bowCenter, bowRadius, stroke);
    canvas.drawCircle(bowCenter, s * 0.06, darkStroke);

    // Key shaft & bit teeth
    canvas.drawLine(
      Offset(s * 0.45, s * 0.50),
      Offset(s * 0.86, s * 0.50),
      stroke,
    );
    canvas.drawLine(
      Offset(s * 0.70, s * 0.50),
      Offset(s * 0.70, s * 0.64),
      stroke,
    );
    canvas.drawLine(
      Offset(s * 0.82, s * 0.50),
      Offset(s * 0.82, s * 0.67),
      stroke,
    );
  }

  void _paintBook(
    Canvas canvas,
    double s,
    Paint stroke,
    Paint darkStroke,
    Paint softFill,
  ) {
    final leftPage =
        Path()
          ..moveTo(s * 0.50, s * 0.28)
          ..quadraticBezierTo(s * 0.30, s * 0.20, s * 0.12, s * 0.26)
          ..lineTo(s * 0.12, s * 0.76)
          ..quadraticBezierTo(s * 0.30, s * 0.70, s * 0.50, s * 0.78)
          ..close();

    final rightPage =
        Path()
          ..moveTo(s * 0.50, s * 0.28)
          ..quadraticBezierTo(s * 0.70, s * 0.20, s * 0.88, s * 0.26)
          ..lineTo(s * 0.88, s * 0.76)
          ..quadraticBezierTo(s * 0.70, s * 0.70, s * 0.50, s * 0.78)
          ..close();

    canvas.drawPath(leftPage, softFill);
    canvas.drawPath(rightPage, softFill);
    canvas.drawPath(leftPage, stroke);
    canvas.drawPath(rightPage, stroke);

    // Text lines inside open pages
    final linePaint =
        Paint()
          ..color = YaadashtColors.primaryDark
          ..strokeWidth = s * 0.042
          ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(s * 0.21, s * 0.41),
      Offset(s * 0.41, s * 0.40),
      linePaint,
    );
    canvas.drawLine(
      Offset(s * 0.21, s * 0.54),
      Offset(s * 0.41, s * 0.53),
      linePaint,
    );
    canvas.drawLine(
      Offset(s * 0.59, s * 0.40),
      Offset(s * 0.79, s * 0.41),
      linePaint,
    );
    canvas.drawLine(
      Offset(s * 0.59, s * 0.53),
      Offset(s * 0.79, s * 0.54),
      linePaint,
    );
  }

  void _paintLantern(
    Canvas canvas,
    double s,
    Paint stroke,
    Paint darkStroke,
    Paint softFill,
  ) {
    // Carry handle ring
    final handle = Rect.fromCircle(
      center: Offset(s * 0.50, s * 0.19),
      radius: s * 0.09,
    );
    canvas.drawArc(handle, math.pi, math.pi, false, stroke);

    // Lantern cap
    final cap =
        Path()
          ..moveTo(s * 0.30, s * 0.32)
          ..lineTo(s * 0.70, s * 0.32)
          ..lineTo(s * 0.62, s * 0.24)
          ..lineTo(s * 0.38, s * 0.24)
          ..close();
    canvas.drawPath(cap, softFill);
    canvas.drawPath(cap, stroke);

    // Glass body
    final glass =
        Path()
          ..moveTo(s * 0.32, s * 0.32)
          ..quadraticBezierTo(s * 0.22, s * 0.54, s * 0.32, s * 0.72)
          ..lineTo(s * 0.68, s * 0.72)
          ..quadraticBezierTo(s * 0.78, s * 0.54, s * 0.68, s * 0.32)
          ..close();
    canvas.drawPath(glass, softFill);
    canvas.drawPath(glass, stroke);

    // Warm flame inside
    final flameFill =
        Paint()
          ..color = const Color(0xFFD97706)
          ..style = PaintingStyle.fill;
    final flame =
        Path()
          ..moveTo(s * 0.50, s * 0.41)
          ..quadraticBezierTo(s * 0.60, s * 0.54, s * 0.50, s * 0.63)
          ..quadraticBezierTo(s * 0.40, s * 0.54, s * 0.50, s * 0.41)
          ..close();
    canvas.drawPath(flame, flameFill);

    // Base stand
    final base = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.27, s * 0.73, s * 0.46, s * 0.11),
      Radius.circular(s * 0.04),
    );
    canvas.drawRRect(base, softFill);
    canvas.drawRRect(base, stroke);
  }

  void _paintClock(
    Canvas canvas,
    double s,
    Paint stroke,
    Paint darkStroke,
    Paint softFill,
  ) {
    final center = Offset(s * 0.50, s * 0.50);
    final radius = s * 0.36;
    canvas.drawCircle(center, radius, softFill);
    canvas.drawCircle(center, radius, stroke);

    // 12, 3, 6, 9 tick marks
    final tickPaint =
        Paint()
          ..color = YaadashtColors.primaryDark
          ..strokeWidth = s * 0.045
          ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(s * 0.50, s * 0.18),
      Offset(s * 0.50, s * 0.24),
      tickPaint,
    );
    canvas.drawLine(
      Offset(s * 0.50, s * 0.76),
      Offset(s * 0.50, s * 0.82),
      tickPaint,
    );
    canvas.drawLine(
      Offset(s * 0.18, s * 0.50),
      Offset(s * 0.24, s * 0.50),
      tickPaint,
    );
    canvas.drawLine(
      Offset(s * 0.76, s * 0.50),
      Offset(s * 0.82, s * 0.50),
      tickPaint,
    );

    // Clock hands at ~10:10
    canvas.drawLine(center, Offset(s * 0.35, s * 0.38), darkStroke);
    canvas.drawLine(center, Offset(s * 0.68, s * 0.36), stroke);
    canvas.drawCircle(
      center,
      s * 0.04,
      Paint()..color = YaadashtColors.primaryDark,
    );
  }

  void _paintApple(
    Canvas canvas,
    double s,
    Paint stroke,
    Paint darkStroke,
    Paint softFill,
  ) {
    // Classic twin-lobed apple silhouette
    final applePath =
        Path()
          ..moveTo(s * 0.50, s * 0.34)
          ..cubicTo(s * 0.34, s * 0.24, s * 0.17, s * 0.34, s * 0.20, s * 0.58)
          ..cubicTo(s * 0.22, s * 0.78, s * 0.38, s * 0.86, s * 0.50, s * 0.81)
          ..cubicTo(s * 0.62, s * 0.86, s * 0.78, s * 0.78, s * 0.80, s * 0.58)
          ..cubicTo(s * 0.83, s * 0.34, s * 0.66, s * 0.24, s * 0.50, s * 0.34)
          ..close();

    final appleFill =
        Paint()
          ..color = const Color(0xFFB91C1C).withValues(alpha: 0.22)
          ..style = PaintingStyle.fill;
    final appleStroke =
        Paint()
          ..color = const Color(0xFF991B1B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke.strokeWidth
          ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(applePath, appleFill);
    canvas.drawPath(applePath, appleStroke);

    // Stem + leaf
    final stem =
        Path()
          ..moveTo(s * 0.50, s * 0.34)
          ..quadraticBezierTo(s * 0.50, s * 0.21, s * 0.56, s * 0.14);
    canvas.drawPath(stem, darkStroke);

    final leaf =
        Path()
          ..moveTo(s * 0.51, s * 0.24)
          ..quadraticBezierTo(s * 0.66, s * 0.14, s * 0.71, s * 0.24)
          ..quadraticBezierTo(s * 0.61, s * 0.31, s * 0.51, s * 0.24)
          ..close();
    final leafFill =
        Paint()
          ..color = primaryColor.withValues(alpha: 0.32)
          ..style = PaintingStyle.fill;
    canvas.drawPath(leaf, leafFill);
    canvas.drawPath(leaf, darkStroke..strokeWidth = s * 0.045);
  }

  void _paintSpoon(
    Canvas canvas,
    double s,
    Paint stroke,
    Paint darkStroke,
    Paint softFill,
  ) {
    // Diagonal single rounded eating spoon (top-right bowl to bottom-left handle)
    canvas.save();
    canvas.translate(s * 0.50, s * 0.50);
    canvas.rotate(-math.pi / 4);

    final bowlRect = Rect.fromCenter(
      center: Offset(0, -s * 0.20),
      width: s * 0.24,
      height: s * 0.32,
    );
    canvas.drawOval(bowlRect, softFill);
    canvas.drawOval(bowlRect, stroke);

    // Tapered handle
    final handle = RRect.fromRectAndRadius(
      Rect.fromLTWH(-s * 0.04, -s * 0.04, s * 0.08, s * 0.42),
      Radius.circular(s * 0.04),
    );
    canvas.drawRRect(handle, softFill);
    canvas.drawRRect(handle, stroke);
    canvas.restore();
  }

  void _paintUmbrella(
    Canvas canvas,
    double s,
    Paint stroke,
    Paint darkStroke,
    Paint softFill,
  ) {
    // Canopy arc + scalloped base
    final canopy =
        Path()
          ..moveTo(s * 0.14, s * 0.50)
          ..arcToPoint(
            Offset(s * 0.86, s * 0.50),
            radius: Radius.circular(s * 0.37),
          )
          ..quadraticBezierTo(s * 0.74, s * 0.44, s * 0.62, s * 0.50)
          ..quadraticBezierTo(s * 0.50, s * 0.44, s * 0.38, s * 0.50)
          ..quadraticBezierTo(s * 0.26, s * 0.44, s * 0.14, s * 0.50)
          ..close();

    canvas.drawPath(canopy, softFill);
    canvas.drawPath(canopy, stroke);

    // Tip + shaft + J-hook handle
    canvas.drawLine(
      Offset(s * 0.50, s * 0.10),
      Offset(s * 0.50, s * 0.14),
      stroke,
    );
    final shaft =
        Path()
          ..moveTo(s * 0.50, s * 0.47)
          ..lineTo(s * 0.50, s * 0.78)
          ..arcToPoint(
            Offset(s * 0.64, s * 0.78),
            radius: Radius.circular(s * 0.07),
            clockwise: false,
          );
    canvas.drawPath(shaft, darkStroke);
  }

  @override
  bool shouldRepaint(covariant _EverydayObjectPainter oldDelegate) {
    return oldDelegate.object != object ||
        oldDelegate.primaryColor != primaryColor;
  }
}

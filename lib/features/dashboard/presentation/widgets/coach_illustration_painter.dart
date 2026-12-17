import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

/// Flat vector illustration of the coach with a clipboard, used in the
/// dashboard hero card. It is a direct port of the design's SVG
/// (viewBox 148 × 156) so it scales crisply and needs no extra package.
///
/// The palette is art-specific on purpose (skin tones etc. are not UI
/// tokens); brand colors match the design system.
class CoachIllustrationPainter extends CustomPainter {
  const CoachIllustrationPainter();

  static const double _w = 148;
  static const double _h = 156;

  static const _peach = Color(0xFFFDE4D4);
  static const _sky = Color(0xFF8FB8D8);
  static const _orange = Color(0xFFF47D3B);
  static const _navy = Color(0xFF1E2538);
  static const _navyLight = Color(0xFF2B3347);
  static const _skin = Color(0xFFF6C3A7);
  static const _skinShade = Color(0xFFF3B898);
  static const _paperLine = Color(0xFFCBD5E1);

  static Paint _fill(Color c) => Paint()..color = c;

  static Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    // "xMidYMid meet" scaling of the 148×156 viewBox.
    final scale = math.min(size.width / _w, size.height / _h);
    canvas.save();
    canvas.translate(
      (size.width - _w * scale) / 2,
      (size.height - _h * scale) / 2,
    );
    canvas.scale(scale);

    _drawBackdrop(canvas);
    _drawCoach(canvas);

    canvas.restore();
  }

  void _drawBackdrop(Canvas canvas) {
    canvas.drawCircle(const Offset(64, 64), 48, _fill(_peach));
    canvas.drawCircle(
      const Offset(102, 106),
      34,
      _fill(_sky.withValues(alpha: 0.35)),
    );

    // Dashed arc (stroke-dasharray 4 4).
    final dashed = Path()
      ..moveTo(22, 36)
      ..cubicTo(44, 10, 86, 10, 112, 36);
    _drawDashed(canvas, dashed, _stroke(_sky, 2), 4, 4);

    // Solid orange arc.
    final arc = Path()
      ..moveTo(114, 42)
      ..cubicTo(132, 62, 132, 94, 114, 114);
    canvas.drawPath(arc, _stroke(_orange, 2));

    // Small leaf + dot.
    final leaf = Path()
      ..moveTo(18, 98)
      ..cubicTo(12, 96, 10, 90, 14, 86)
      ..cubicTo(18, 90, 20, 94, 18, 98)
      ..close();
    canvas.drawPath(leaf, _fill(_sky));
    canvas.drawCircle(const Offset(126, 64), 4, _fill(_orange));
  }

  void _drawCoach(Canvas canvas) {
    // Ponytail.
    final ponytail = Path()
      ..moveTo(56, 38)
      ..cubicTo(45, 40, 39, 50, 41, 62)
      ..cubicTo(42, 68, 38, 73, 35, 76)
      ..cubicTo(42, 78, 49, 73, 51, 66)
      ..cubicTo(53, 59, 53, 49, 58, 44)
      ..lineTo(56, 38)
      ..close();
    canvas.drawPath(ponytail, _fill(_navy));

    // Neck + head.
    _rrect(canvas, 63, 45, 8, 12, 4, _fill(_skinShade));
    canvas.drawCircle(const Offset(68, 37), 11, _fill(_skin));

    // Hair on top + orange hair tie.
    final hair = Path()
      ..moveTo(57, 36)
      ..cubicTo(57, 29.5, 62.5, 25, 69, 25)
      ..cubicTo(74.5, 25, 78.5, 28.5, 79, 33)
      ..cubicTo(74, 32, 69, 34, 66, 39)
      ..cubicTo(64, 42, 60, 42, 57, 36)
      ..close();
    canvas.drawPath(hair, _fill(_navy));
    _rrect(canvas, 55, 36, 4, 6, 2, _fill(_orange));

    // Torso + zipper.
    final torso = Path()
      ..moveTo(55, 56)
      ..cubicTo(55, 53, 58, 51, 62, 51)
      ..lineTo(74, 51)
      ..cubicTo(78, 51, 81, 53, 81, 56)
      ..lineTo(84, 78)
      ..lineTo(52, 78)
      ..lineTo(55, 56)
      ..close();
    canvas.drawPath(torso, _fill(_navy));
    _rrect(canvas, 67, 51, 2.2, 14, 1.1, _fill(_orange));

    // Waist + legs + seam.
    _rrect(canvas, 54, 78, 28, 7, 2, _fill(_skin));
    final legs = Path()
      ..moveTo(53, 85)
      ..lineTo(83, 85)
      ..lineTo(87, 136)
      ..lineTo(73, 136)
      ..lineTo(68, 106)
      ..lineTo(63, 136)
      ..lineTo(49, 136)
      ..lineTo(53, 85)
      ..close();
    canvas.drawPath(legs, _fill(_navyLight));
    canvas.drawLine(
      const Offset(57, 88),
      const Offset(54, 132),
      _stroke(_sky.withValues(alpha: 0.5), 1.5),
    );

    // Left arm (relaxed).
    final leftArm = Path()
      ..moveTo(55, 55)
      ..lineTo(46, 82)
      ..lineTo(50, 96);
    canvas.drawPath(leftArm, _stroke(_skin, 5.5));

    _drawClipboard(canvas);

    // Right arm (holding the clipboard) is drawn on top of it.
    final rightArm = Path()
      ..moveTo(80, 56)
      ..lineTo(84, 74)
      ..lineTo(92, 81);
    canvas.drawPath(rightArm, _stroke(_skin, 5.5));
  }

  void _drawClipboard(Canvas canvas) {
    canvas.save();
    canvas.translate(78, 66);
    canvas.rotate(-10 * math.pi / 180);

    _rrect(canvas, 0, 3, 24, 31, 4, _fill(_navy)); // board
    _rrect(canvas, 3, 6, 18, 25, 2, _fill(Colors.white)); // paper
    _rrect(canvas, 7, 1, 10, 4.5, 2, _fill(_orange)); // clip
    _rrect(canvas, 5.5, 10, 9, 2, 1, _fill(_orange));
    _rrect(canvas, 5.5, 15, 13, 1.8, 0.9, _fill(_sky));
    _rrect(canvas, 5.5, 19.5, 11, 1.8, 0.9, _fill(_paperLine));
    _rrect(canvas, 5.5, 24, 12, 1.8, 0.9, _fill(_paperLine));

    canvas.restore();
  }

  static void _rrect(
    Canvas canvas,
    double x,
    double y,
    double w,
    double h,
    double r,
    Paint paint,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      paint,
    );
  }

  static void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint,
    double dash,
    double gap,
  ) {
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CoachIllustrationPainter oldDelegate) => false;
}

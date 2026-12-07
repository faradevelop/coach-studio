import 'dart:ui' show PointMode;

import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Flat page canvas with the subtle dot grid of the 2026 design.
///
/// Static and cheap: painted once inside a [RepaintBoundary], never rebuilt
/// by scrolling content placed on top of it.
class AppDotGridBackground extends StatelessWidget {
  final double spacing;
  final Color? color;
  final Color? dotColor;

  const AppDotGridBackground({
    super.key,
    this.spacing = 18,
    this.color,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _DotGridPainter(
          spacing: spacing,
          color: color ?? AppColors.background,
          dotColor: dotColor ?? AppColors.textPrimary.withValues(alpha: 0.065),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  final double spacing;
  final Color color;
  final Color dotColor;

  const _DotGridPainter({
    required this.spacing,
    required this.color,
    required this.dotColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);

    final points = <Offset>[];
    final half = spacing / 2;
    for (var y = half; y < size.height; y += spacing) {
      for (var x = half; x < size.width; x += spacing) {
        points.add(Offset(x, y));
      }
    }

    canvas.drawPoints(
      PointMode.points,
      points,
      Paint()
        ..color = dotColor
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter old) =>
      old.spacing != spacing || old.color != color || old.dotColor != dotColor;
}

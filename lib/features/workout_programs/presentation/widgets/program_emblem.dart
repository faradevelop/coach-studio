import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Flat dumbbell badge shown at the start of a program card.
///
/// Drawn on a 64 x 64 canvas and scaled to [size], so it stays crisp at any
/// size and needs no asset.
class ProgramEmblem extends StatelessWidget {
  final double size;

  const ProgramEmblem({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: const CustomPaint(painter: _ProgramEmblemPainter()),
      ),
    );
  }
}

class _ProgramEmblemPainter extends CustomPainter {
  const _ProgramEmblemPainter();

  static const double _viewBox = 64;

  static Paint _fill(Color color) => Paint()..color = color;

  static void _roundedRect(
    Canvas canvas,
    Rect rect,
    double radius,
    Paint paint,
  ) {
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)), paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _viewBox);

    // Tile + soft sky disc.
    _roundedRect(
      canvas,
      const Rect.fromLTWH(0, 0, 64, 64),
      20,
      _fill(AppColors.accentSoft.withValues(alpha: 0.6)),
    );
    canvas.drawCircle(
      const Offset(32, 32),
      19,
      _fill(AppColors.accent.withValues(alpha: 0.35)),
    );

    // Bar, plates and the small accent dot.
    _roundedRect(
      canvas,
      const Rect.fromLTWH(14, 29, 36, 6),
      3,
      _fill(AppColors.secondary),
    );
    final plate = _fill(AppColors.primary);
    _roundedRect(canvas, const Rect.fromLTWH(17, 21, 6, 22), 3, plate);
    _roundedRect(canvas, const Rect.fromLTWH(41, 21, 6, 22), 3, plate);
    canvas.drawCircle(const Offset(32, 15), 3.5, plate);
  }

  @override
  bool shouldRepaint(covariant _ProgramEmblemPainter oldDelegate) => false;
}

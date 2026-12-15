import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Opaque handle to one icon of the app.
///
/// UI code never looks inside it: it only passes it around (`AppIcons.*`)
/// and renders it with [AppIcon]. The concrete subclasses are private on
/// purpose, so no other file can depend on the underlying icon package.
sealed class AppIconData {
  const AppIconData();

  const factory AppIconData.huge(List<List<dynamic>> glyph) = _HugeGlyph;
  const factory AppIconData.material(IconData glyph) = _MaterialGlyph;
}

final class _HugeGlyph extends AppIconData {
  const _HugeGlyph(this.glyph);
  final List<List<dynamic>> glyph;
}

final class _MaterialGlyph extends AppIconData {
  const _MaterialGlyph(this.glyph);
  final IconData glyph;
}

/// The single widget that renders an [AppIconData].
///
/// [size] and [color] fall back to the ambient [IconTheme].
/// [strokeWidth] only applies to stroke-based glyphs and is ignored otherwise.
class AppIcon extends StatelessWidget {
  final AppIconData icon;
  final double? size;
  final Color? color;
  final double? strokeWidth;

  const AppIcon({
    required this.icon,
    super.key,
    this.size,
    this.color,
    this.strokeWidth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final resolvedSize = size ?? theme.size ?? 24;
    final resolvedColor = color ?? theme.color;

    return switch (icon) {
      _HugeGlyph(:final glyph) => HugeIcon(
        icon: glyph,
        size: resolvedSize,
        color: resolvedColor,
        strokeWidth: strokeWidth,
      ),
      _MaterialGlyph(:final glyph) => Icon(
        glyph,
        size: resolvedSize,
        color: resolvedColor,
      ),
    };
  }
}

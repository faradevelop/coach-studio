import 'package:material_ui/material_ui.dart';

/// Tap target with the design's "spring press" feedback (scale to 0.96 and
/// bounce back).
///
/// The app theme disables ink splashes globally, so this is the visible
/// touch feedback for custom (non-Material) buttons, cards and nav items.
/// It needs no [Material] ancestor, so it is safe inside the floating nav.
///
/// Pass `onTap: null` for a non-interactive look (no scale, no cursor).
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  /// Replaces the descendants' semantics when provided (e.g. icon-only
  /// buttons or nav items).
  final String? semanticLabel;
  final bool? selected;

  const PressableScale({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.96,
    this.semanticLabel,
    this.selected,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  static const _spring = Cubic(0.34, 1.56, 0.64, 1);

  bool _pressed = false;

  bool get _enabled => widget.onTap != null;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  void didUpdateWidget(covariant PressableScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && _pressed) _pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.semanticLabel;

    final semantics = Semantics(
      button: true,
      enabled: _enabled,
      selected: widget.selected,
      label: label,
      excludeSemantics: label != null,
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (details) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          child: AnimatedScale(
            scale: _pressed ? widget.pressedScale : 1,
            duration: const Duration(milliseconds: 200),
            curve: _spring,
            child: widget.child,
          ),
        ),
      ),
    );

    return label == null ? MergeSemantics(child: semantics) : semantics;
  }
}

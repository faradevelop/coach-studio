import 'dart:math' as math;

import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the content of an open dropdown panel. [close] dismisses it.
typedef AnchoredPanelBuilder =
    Widget Function(BuildContext context, VoidCallback close);

/// What the anchor can do with its dropdown.
abstract interface class AnchoredDropdownHandle {
  /// Id of the panel that is currently open, or null.
  Object? get openId;

  /// Opens the panel [id] under the anchor; tapping the same [id] again
  /// closes it, a different [id] swaps the content in place.
  void toggle(Object id, AnchoredPanelBuilder panelBuilder);

  void close();
}

/// Hosts an anchor (e.g. a row of filter chips) and shows a dropdown panel
/// right under it, as an overlay: the panel floats ABOVE the content below
/// the anchor and never pushes it down.
///
/// While a panel is open, everything outside the anchor swallows taps and
/// only closes the panel, so the content underneath can neither be tapped
/// nor scrolled by accident. The anchor itself stays interactive, so the
/// user can switch between its items with a single tap.
class AnchoredDropdown extends StatefulWidget {
  final Widget Function(BuildContext context, AnchoredDropdownHandle dropdown)
  builder;
  final double maxPanelHeight;

  const AnchoredDropdown({
    super.key,
    required this.builder,
    this.maxPanelHeight = 320,
  });

  @override
  State<AnchoredDropdown> createState() => _AnchoredDropdownState();
}

class _AnchoredDropdownState extends State<AnchoredDropdown>
    with WidgetsBindingObserver
    implements AnchoredDropdownHandle {
  static const double _gap = 6;
  static const double _screenMargin = 12;
  static const double _minPanelHeight = 120;

  final LayerLink _link = LayerLink();
  final GlobalKey _anchorKey = GlobalKey();

  OverlayEntry? _entry;
  Object? _openId;
  AnchoredPanelBuilder? _panelBuilder;

  @override
  Object? get openId => _openId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _removeEntry();
    super.dispose();
  }

  /// Keyboard / window changes move the anchor: rebuild the overlay.
  @override
  void didChangeMetrics() => _entry?.markNeedsBuild();

  @override
  void toggle(Object id, AnchoredPanelBuilder panelBuilder) {
    if (_openId == id) {
      close();
      return;
    }

    // The keyboard would cover the panel.
    FocusManager.instance.primaryFocus?.unfocus();

    _openId = id;
    _panelBuilder = panelBuilder;

    final entry = _entry;
    if (entry == null) {
      final created = OverlayEntry(builder: _buildOverlay);
      _entry = created;
      Overlay.of(context).insert(created);
    } else {
      entry.markNeedsBuild();
    }
    setState(() {});
  }

  @override
  void close() {
    if (_entry == null) return;
    _removeEntry();
    _openId = null;
    _panelBuilder = null;
    if (mounted) setState(() {});
  }

  void _removeEntry() {
    final entry = _entry;
    if (entry == null) return;
    _entry = null;
    entry.remove();
    entry.dispose();
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    final anchorBox = _anchorKey.currentContext?.findRenderObject();
    final overlayBox = Overlay.of(context).context.findRenderObject();
    final panelBuilder = _panelBuilder;
    if (panelBuilder == null ||
        anchorBox is! RenderBox ||
        !anchorBox.attached ||
        !anchorBox.hasSize ||
        overlayBox is! RenderBox) {
      return const SizedBox.shrink();
    }

    final origin = anchorBox.localToGlobal(Offset.zero, ancestor: overlayBox);
    final hole = origin & anchorBox.size;
    final overlaySize = overlayBox.size;
    final keyboard = MediaQuery.viewInsetsOf(overlayContext).bottom;

    final below =
        overlaySize.height -
        keyboard -
        hole.bottom -
        _gap -
        _screenMargin;
    final maxHeight = below.clamp(_minPanelHeight, widget.maxPanelHeight);

    Widget barrier(double l, double t, double r, double b) => Positioned(
      left: l,
      top: t,
      width: math.max(0, r - l),
      height: math.max(0, b - t),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: close,
        child: const SizedBox.expand(),
      ),
    );

    final top = math.max(0.0, hole.top);

    return Stack(
      children: [
        // Four barriers around the anchor: the anchor itself stays tappable.
        barrier(0, 0, overlaySize.width, top),
        barrier(0, hole.bottom, overlaySize.width, overlaySize.height),
        barrier(0, top, hole.left, hole.bottom),
        barrier(hole.right, top, overlaySize.width, hole.bottom),
        Positioned(
          left: 0,
          top: 0,
          child: CompositedTransformFollower(
            link: _link,
            showWhenUnlinked: false,
            targetAnchor: Alignment.bottomCenter,
            followerAnchor: Alignment.topCenter,
            offset: const Offset(0, _gap),
            child: SizedBox(
              width: anchorBox.size.width,
              child: _PanelShell(
                maxHeight: maxHeight.toDouble(),
                child: KeyedSubtree(
                  // A different item gets a fresh panel (and fresh state).
                  key: ValueKey(_openId),
                  child: panelBuilder(overlayContext, close),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: KeyedSubtree(
        key: _anchorKey,
        child: widget.builder(context, this),
      ),
    );
  }
}

/// Card chrome + enter animation shared by every panel.
class _PanelShell extends StatelessWidget {
  final double maxHeight;
  final Widget child;

  const _PanelShell({required this.maxHeight, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * -6),
          child: child,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.overlay,
        ),
        child: Material(
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: const BorderSide(color: AppColors.outline),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: child,
          ),
        ),
      ),
    );
  }
}

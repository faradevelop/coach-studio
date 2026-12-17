import 'dart:math' as math;

import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/inputs/app_choice_grid.dart';
import 'package:material_ui/material_ui.dart';

/// Single-choice horizontal list of cards. [visibleCount] cards are fully
/// visible at rest, and when more options exist a [peek] fraction of the next
/// card shows at the end edge as a scroll hint; the rest is reached by
/// scrolling. The first option sits
/// at the reading-start edge (right in RTL), and a pre-selected option that
/// would be off-screen is scrolled into view initially.
///
/// With [allowDeselect], tapping the selected card reports `null`.
class AppChoiceScroller<T> extends StatefulWidget {
  final String? label;
  final List<T> options;
  final T? selected;
  final String Function(T) labelBuilder;
  final ValueChanged<T?> onChanged;
  final AppChoiceTone tone;
  final int visibleCount;

  /// Fraction of the next card left visible as a scroll hint (0 disables it).
  /// Ignored when every option already fits.
  final double peek;
  final double cardHeight;
  final double gap;
  final bool allowDeselect;
  final bool enabled;

  const AppChoiceScroller({
    super.key,
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onChanged,
    this.label,
    this.tone = AppChoiceTone.primary,
    this.visibleCount = 2,
    this.peek = 0.22,
    this.cardHeight = 56,
    this.gap = 10,
    this.allowDeselect = true,
    this.enabled = true,
  });

  @override
  State<AppChoiceScroller<T>> createState() => _AppChoiceScrollerState<T>();
}

class _AppChoiceScrollerState<T> extends State<AppChoiceScroller<T>> {
  ScrollController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  double _initialOffset(double cardWidth, double viewportWidth) {
    final index = widget.selected != null
        ? widget.options.indexOf(widget.selected as T)
        : -1;
    if (widget.selected == null || index < 0) return 0;
    final count = widget.options.length;
    final total = count * cardWidth + (count - 1) * widget.gap;
    final maxOffset = math.max(0.0, total - viewportWidth);
    return math.min(index * (cardWidth + widget.gap), maxOffset);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 2, right: 2),
            child: Text(
              widget.label!,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary.withValues(alpha: 0.8),
              ),
            ),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            final hasMore = widget.options.length > widget.visibleCount;
            final peek = hasMore ? widget.peek : 0.0;
            // visibleCount full cards + `peek` of the next one, each followed
            // by a gap, must fill the viewport exactly.
            final cardWidth =
                (constraints.maxWidth - widget.gap * widget.visibleCount) /
                (widget.visibleCount + peek);
            _controller ??= ScrollController(
              initialScrollOffset: _initialOffset(
                cardWidth,
                constraints.maxWidth,
              ),
            );

            return SizedBox(
              height: widget.cardHeight,
              child: ListView.separated(
                controller: _controller,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: widget.options.length,
                separatorBuilder: (_, _) => SizedBox(width: widget.gap),
                itemBuilder: (_, index) {
                  final option = widget.options[index];
                  final isSelected = option == widget.selected;
                  return SizedBox(
                    width: cardWidth,
                    child: AppChoiceTile(
                      label: widget.labelBuilder(option),
                      tone: widget.tone,
                      isSelected: isSelected,
                      height: widget.cardHeight,
                      onTap: !widget.enabled
                          ? null
                          : () {
                              if (isSelected) {
                                if (widget.allowDeselect) {
                                  widget.onChanged(null);
                                }
                              } else {
                                widget.onChanged(option);
                              }
                            },
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

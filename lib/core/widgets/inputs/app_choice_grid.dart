import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:material_ui/material_ui.dart';

/// Color personality of the selected tile.
enum AppChoiceTone { primary, accent }

/// Single-choice grid of equal-width tiles (gender, goal, level ...).
/// The first option sits at the reading-start edge (right in RTL).
///
/// With [allowDeselect], tapping the selected tile reports `null`.
class AppChoiceGrid<T> extends StatelessWidget {
  final String? label;
  final List<T> options;
  final T? selected;
  final String Function(T) labelBuilder;
  final ValueChanged<T?> onChanged;
  final int columns;
  final AppChoiceTone tone;
  final bool allowDeselect;
  final bool enabled;

  const AppChoiceGrid({
    super.key,
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onChanged,
    this.label,
    this.columns = 2,
    this.tone = AppChoiceTone.primary,
    this.allowDeselect = true,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < options.length; i += columns) {
      if (i > 0) rows.add(const SizedBox(height: 10));
      rows.add(
        Row(
          children: [
            for (var j = 0; j < columns; j++) ...[
              if (j > 0) const SizedBox(width: 10),
              Expanded(
                child: i + j < options.length
                    ? AppChoiceTile(
                        label: labelBuilder(options[i + j]),
                        tone: tone,
                        isSelected: options[i + j] == selected,
                        onTap: !enabled
                            ? null
                            : () {
                                final option = options[i + j];
                                if (option == selected) {
                                  if (allowDeselect) onChanged(null);
                                } else {
                                  onChanged(option);
                                }
                              },
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 2, right: 2),
            child: Text(
              label!,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary.withValues(alpha: 0.8),
              ),
            ),
          ),
        ...rows,
      ],
    );
  }
}

/// One selectable tile (shared by [AppChoiceGrid] and `AppChoiceScroller`).
class AppChoiceTile extends StatelessWidget {
  final String label;
  final AppChoiceTone tone;
  final bool isSelected;
  final VoidCallback? onTap;
  final double height;

  const AppChoiceTile({
    super.key,
    required this.label,
    required this.tone,
    required this.isSelected,
    required this.onTap,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final isPrimary = tone == AppChoiceTone.primary;
    final selectedBackground = isPrimary
        ? AppColors.primarySoft
        : AppColors.accentSoft.withValues(alpha: 0.7);
    final selectedBorder = isPrimary ? AppColors.primary : AppColors.accent;
    final selectedForeground = isPrimary
        ? AppColors.primaryDark
        : AppColors.accentDark;

    return PressableScale(
      onTap: onTap,
      semanticLabel: label,
      selected: isSelected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? selectedBackground : AppColors.background,
          borderRadius: BorderRadius.circular(AppRadius.lg - 4),
          border: Border.all(
            color: isSelected ? selectedBorder : AppColors.outline,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body.copyWith(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? selectedForeground : AppColors.textSecondary,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }
}

import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Filter pill shared by the exercise / athlete / program filter bars.
///
/// [icon], [showChevron] and [isOpen] are optional and default to off, so
/// existing call sites render exactly as before.
class AppFilterChip extends StatelessWidget {
  final String label;
  final String? activeLabel;
  final bool? isActive; // defaults to `activeLabel != null`
  final VoidCallback onTap;
  final VoidCallback onClear;

  /// Small glyph shown after the label (e.g. an [AppIcon], ~16px).
  final Widget? icon;

  /// Shows a dropdown chevron while the chip is inactive.
  final bool showChevron;

  /// The chip's dropdown is currently open: accent border and the chevron
  /// points up.
  final bool isOpen;

  const AppFilterChip({
    super.key,
    required this.label,
    required this.onTap,
    required this.onClear,
    this.activeLabel,
    this.isActive,
    this.icon,
    this.showChevron = false,
    this.isOpen = false,
  });

  @override
  Widget build(BuildContext context) {
    final active = isActive ?? activeLabel != null;
    final highlighted = active || isOpen;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsetsDirectional.only(
          end: active ? 12 : 14,
          start: active ? 12 : 14,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: highlighted ? AppColors.accent : AppColors.outline,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 8)],
            Text(
              active ? '$label : $activeLabel' : label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
                color: highlighted
                    ? AppColors.accentDark
                    : AppColors.textSecondary,
                leadingDistribution: TextLeadingDistribution.even,
              ),
            ),

            if (showChevron && !active) ...[
              const SizedBox(width: 6),
              AnimatedRotation(
                turns: isOpen ? 0.5 : 0,
                duration: const Duration(milliseconds: 180),
                child: AppIcon(
                  icon: AppIcons.chevronDown,
                  size: 18,
                  color: isOpen
                      ? AppColors.accentDark
                      : AppColors.textSecondary,
                ),
              ),
            ],
            if (active) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onClear,
                child: Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.accentDark,
                    shape: BoxShape.circle,
                  ),
                  child: const AppIcon(
                    icon: AppIcons.close,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

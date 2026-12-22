import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/core/widgets/sheets/app_bottom_sheet_frame.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet for picking exactly ONE value from a short list.
///
/// Full-width rows; a single tap selects the row and closes the sheet
/// (no confirm / cancel buttons). [show] resolves to the tapped option, or
/// `null` when the sheet was dismissed (barrier tap / drag / system back),
/// so the caller's applied state is never touched on dismiss.
///
/// Opens on the root navigator through [AppBottomSheetFrame] (keyboard-aware,
/// covers the floating bottom navigation).
class SingleSelectBottomSheet<T> extends StatelessWidget {
  final String title;
  final List<T> options;
  final T? selected;
  final String Function(T) labelBuilder;
  final AppIconData Function(T)? iconBuilder;

  const SingleSelectBottomSheet({
    super.key,
    required this.title,
    required this.options,
    required this.labelBuilder,
    this.selected,
    this.iconBuilder,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<T> options,
    required String Function(T) labelBuilder,
    T? selected,
    AppIconData Function(T)? iconBuilder,
  }) {
    return AppBottomSheetFrame.show<T>(
      context: context,
      builder: (_) => SingleSelectBottomSheet<T>(
        title: title,
        options: options,
        selected: selected,
        labelBuilder: labelBuilder,
        iconBuilder: iconBuilder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTextStyles.titleMedium.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionRow(
                icon: iconBuilder != null ? iconBuilder!(option) : null,
                label: labelBuilder(option),
                isSelected: option == selected,
                onTap: () => Navigator.of(context).pop(option),
              ),
            ),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  final AppIconData? icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionRow({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: label,
      selected: isSelected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondarySoft : AppColors.secondarySoft,
          borderRadius: BorderRadius.circular(AppRadius.lg - 2),
          border: Border.all(
            color: isSelected ? AppColors.accent : Colors.transparent,
            width: 1.6,
          ),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              AppIcon(
                icon: icon!,
                size: 20,
                color: AppColors.accentDark,
                strokeWidth: 1.8,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontSize: 14.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.secondaryDark
                      : AppColors.textPrimary,
                ),
              ),
            ),
            if (isSelected)
              const AppIcon(
                icon: AppIcons.check,
                size: 20,
                color: AppColors.accentDark,
              ),
          ],
        ),
      ),
    );
  }
}

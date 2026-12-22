import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/sheets/app_form_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user pick the target day of a move and confirm it.
///
/// Resolves to the selected day (int), or `null` when cancelled / dismissed.
class MoveToDaySheet extends StatefulWidget {
  final int currentDay;
  final int totalDays;

  /// day -> number of exercises already on that day.
  final Map<int, int> exerciseCounts;

  const MoveToDaySheet({
    super.key,
    required this.currentDay,
    required this.totalDays,
    required this.exerciseCounts,
  });

  static Future<int?> show(
    BuildContext context, {
    required int currentDay,
    required int totalDays,
    required Map<int, int> exerciseCounts,
  }) {
    return AppFormBottomSheet.show<int>(
      context: context,
      builder: (_) => MoveToDaySheet(
        currentDay: currentDay,
        totalDays: totalDays,
        exerciseCounts: exerciseCounts,
      ),
    );
  }

  @override
  State<MoveToDaySheet> createState() => _MoveToDaySheetState();
}

class _MoveToDaySheetState extends State<MoveToDaySheet> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final days = [
      for (var d = 1; d <= widget.totalDays; d++)
        if (d != widget.currentDay) d,
    ];

    return AppFormBottomSheet(
      icon: AppIcon(
        icon: AppIcons.transfer,
        size: 24,
        color: AppColors.primary,
        strokeWidth: 1.8,
      ),
      title: 'انتقال تمرین',
      subtitle: 'تمرین به انتهای روز انتخاب‌شده اضافه می‌شود',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final day in days)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _DayOptionTile(
                day: day,
                count: widget.exerciseCounts[day] ?? 0,
                isSelected: _selected == day,
                onTap: () => setState(() => _selected = day),
              ),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'انصراف',
                  variant: AppButtonVariant.neutral,
                  textStyle: AppButton.sheetLabel,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  text: 'انتقال',
                  variant: AppButtonVariant.dark,
                  textStyle: AppButton.sheetLabel,
                  // Disabled until a day is chosen.
                  onPressed: _selected == null
                      ? null
                      : () => Navigator.of(context).pop(_selected),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayOptionTile extends StatelessWidget {
  final int day;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _DayOptionTile({
    required this.day,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      selected: isSelected,
      elevated: false,
      radius: AppRadius.lg - 4,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface,
              border: Border.all(
                color: isSelected ? AppColors.secondary : AppColors.disabled,
                width: isSelected ? 6 : 1.4,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'روز ${day.persianNumber}',
              style: AppTextStyles.body.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            count == 0 ? 'بدون تمرین' : '${count.persianNumber} تمرین',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

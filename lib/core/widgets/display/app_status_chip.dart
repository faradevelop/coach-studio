import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

enum AppStatusType { success, info, warning, error }

/// Status pill: coloured dot + label on a tinted background
/// (Active / In Progress / Pending / Overdue in the design reference).
class AppStatusChip extends StatelessWidget {
  final String label;
  final AppStatusType type;
  final bool showDot;
  final Widget? icon;

  const AppStatusChip({
    super.key,
    required this.label,
    required this.type,
    this.showDot = true,
    this.icon,
  });

  Color get _background => switch (type) {
    AppStatusType.success => AppColors.successSoft,
    AppStatusType.info => AppColors.infoSoft,
    AppStatusType.warning => AppColors.warningSoft,
    AppStatusType.error => AppColors.errorSoft,
  };

  Color get _dot => switch (type) {
    AppStatusType.success => AppColors.success,
    AppStatusType.info => AppColors.info,
    AppStatusType.warning => AppColors.warning,
    AppStatusType.error => AppColors.error,
  };

  Color get _foreground => switch (type) {
    AppStatusType.success => AppColors.successDark,
    AppStatusType.info => AppColors.infoDark,
    AppStatusType.warning => AppColors.warningDark,
    AppStatusType.error => AppColors.errorDark,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: (type == AppStatusType.info && icon != null)
            ? AppColors.secondary
            : _background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon != null
              ? icon!
              : Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _dot,
                    shape: BoxShape.circle,
                  ),
                ),

          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: (type == AppStatusType.info && icon != null)
                    ? AppColors.onSecondary
                    : _foreground,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

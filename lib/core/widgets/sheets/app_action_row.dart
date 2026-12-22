import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:material_ui/material_ui.dart';

/// Color personality of an [AppActionRow].
enum AppActionRowTone {
  neutral(
    AppColors.secondarySoft,
    AppColors.textPrimary,
    AppColors.textDisabled,
  ),
  danger(AppColors.roseSoft, AppColors.roseDark, AppColors.roseLight);

  final Color background;
  final Color foreground;
  final Color chevron;

  const AppActionRowTone(this.background, this.foreground, this.chevron);
}

/// Full-width tappable action row used by action bottom sheets
/// (icon · label · optional chevron).
class AppActionRow extends StatelessWidget {
  final AppIconData icon;
  final Color iconColor;
  final String label;
  final AppActionRowTone tone;
  final bool showChevron;
  final VoidCallback onTap;

  const AppActionRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.tone = AppActionRowTone.neutral,
    this.showChevron = false,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: BorderRadius.circular(AppRadius.lg - 4),
        ),
        child: Row(
          children: [
            AppIcon(icon: icon, size: 20, color: iconColor, strokeWidth: 1.8),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: tone.foreground,
                ),
              ),
            ),
            if (showChevron)
              AppIcon(
                icon: AppIcons.chevronRight,
                size: 22,
                color: tone.chevron,
              ),
          ],
        ),
      ),
    );
  }
}

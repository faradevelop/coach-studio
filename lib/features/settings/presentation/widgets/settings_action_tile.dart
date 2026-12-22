import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/features/settings/presentation/widgets/settings_icon_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Color personality of a [SettingsActionTile].
enum SettingsActionTone {
  /// Sky-tinted tile, navy title (e.g. change password).
  neutral,

  /// Rose-tinted tile, rose title (e.g. sign out).
  danger,
}

/// Full-width tappable card: tinted icon tile, title + subtitle and a
/// trailing chevron. Spring-press feedback like the rest of the app.
class SettingsActionTile extends StatelessWidget {
  final Widget icon;
  final String title;
  final String subtitle;
  final SettingsActionTone tone;
  final VoidCallback? onTap;

  const SettingsActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.tone = SettingsActionTone.neutral,
  });

  bool get _isDanger => tone == SettingsActionTone.danger;

  Color get _tileBackground =>
      _isDanger ? AppColors.roseSoft : AppColors.accentSoft;

  Color get _titleColor =>
      _isDanger ? AppColors.roseDark : AppColors.textPrimary;

  Color get _chevronBackground => _isDanger
      ? AppColors.roseSoft.withValues(alpha: 0.7)
      : AppColors.background;

  Color get _chevronColor =>
      _isDanger ? AppColors.roseLight : AppColors.textDisabled;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: '$title، $subtitle',
      child: AppSurface(
        radius: AppRadius.card,
        padding: const EdgeInsets.all(16),
        shadows: AppShadows.bento,
        borderColor: AppColors.surface,
        child: Row(
          children: [
            SettingsIconTile(icon: icon, background: _tileBackground, size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: _titleColor,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _chevronBackground,
                shape: BoxShape.circle,
              ),
              child: AppIcon(
                icon: AppIcons.chevronRight,
                size: 20,
                color: _chevronColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

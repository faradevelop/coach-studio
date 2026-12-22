import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Membership-status zone at the bottom of the page: archives an active
/// athlete or restores an archived one. [onTap] reports the tap; the
/// confirmation flow belongs to the page.
class AthleteArchiveCard extends StatelessWidget {
  final bool isArchived;
  final bool isLoading;
  final VoidCallback onTap;

  const AthleteArchiveCard({
    super.key,
    required this.isArchived,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = isArchived ? AppColors.accentDark : AppColors.roseDark;
    final background = isArchived ? AppColors.accentSoft : AppColors.roseSoft;
    final border = isArchived
        ? AppColors.accent.withValues(alpha: 0.5)
        : AppColors.rose.withValues(alpha: 0.28);
    final label = isArchived ? 'بازگردانی ورزشکار' : 'بایگانی کردن ورزشکار';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.outline),
        boxShadow: AppShadows.bento,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.warningSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: AppIcon(
                  icon: isArchived
                      ? AppIcons.unarchiveOutlined
                      : AppIcons.archiveOutlined,
                  size: 18,
                  color: AppColors.warningDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArchived
                          ? 'ورزشکار بایگانی شده است'
                          : 'بایگانی ورزشکار',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isArchived
                          ? 'با بازگردانی، این ورزشکار دوباره در لیست شاگردان فعال نمایش داده می‌شود.'
                          : 'در صورت توقف موقت تمرینات، می‌توانید این ورزشکار را بایگانی کنید تا در لیست شاگردان فعال نمایش داده نشود.',
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 11,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Opacity(
            opacity: isLoading ? 0.8 : 1,
            child: PressableScale(
              onTap: isLoading ? null : onTap,
              semanticLabel: label,
              child: Container(
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: border),
                ),
                child: isLoading
                    ? LoadingAnimationWidget.waveDots(
                        color: foreground,
                        size: 24,
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon(
                            icon: isArchived
                                ? AppIcons.unarchiveOutlined
                                : AppIcons.archiveOutlined,
                            size: 18,
                            color: foreground,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            label,
                            style: AppTextStyles.button.copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: foreground,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

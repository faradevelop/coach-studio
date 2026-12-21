import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_circle_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// Fixed top bar: brand badge + "Coach Studio / پنل مربیگری" on the start
/// side, notifications button on the end side.
///
/// [onNotificationsTap] is null for now (the button is purely visual until
/// notifications exist).
class DashboardHeader extends StatelessWidget {
  final VoidCallback? onNotificationsTap;

  const DashboardHeader({super.key, this.onNotificationsTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const _BrandBadge(),
        const SizedBox(width: 10),
        const _BrandTitle(),
        const Spacer(),
        AppCircleIconButton(
          label: 'اعلان‌ها',
          onTap: onNotificationsTap,
          child: AppIcon(
            icon: AppIcons.notifications,
            size: 18,
            color: AppColors.textPrimary,
            strokeWidth: 2.2,
          ),
        ),
      ],
    );
  }
}

class _BrandBadge extends StatelessWidget {
  const _BrandBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppColors.brandBadgeGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppShadows.orangeAura,
      ),
      child: AppIcon(
        icon: AppIcons.dumbbell,
        size: 20,
        color: AppColors.onPrimary,
        strokeWidth: 2.4,
      ),
    );
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Coach Studio',
          style: AppTextStyles.titleMedium.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'پنل مربیگری',
              style: AppTextStyles.caption.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

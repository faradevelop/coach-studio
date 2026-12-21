import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Section title with a small tinted icon tile and an optional text action
/// ("مشاهده همه ‹"). While [isActionLoading] is true, wave dots take the
/// action's place.
class DashboardSectionHeader extends StatelessWidget {
  final String title;
  final Widget icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isActionLoading;

  const DashboardSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    this.actionLabel,
    this.onAction,
    this.isActionLoading = false,
  });

  /// Fixed row height, so the title doesn't move when the state changes.
  static const double _height = 32;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: SizedBox(
        height: _height,
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: icon,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: AppTextStyles.titleMedium.copyWith(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            if (isActionLoading)
              Semantics(
                label: 'در حال بارگذاری',
                child: LoadingAnimationWidget.waveDots(
                  color: AppColors.accentDark,
                  size: 24,
                ),
              )
            else if (actionLabel != null && onAction != null)
              PressableScale(
                onTap: onAction,
                pressedScale: 0.94,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        actionLabel!,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentDark,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const AppIcon(
                        icon: AppIcons.chevronRight,
                        size: 16,
                        color: AppColors.accentDark,
                        strokeWidth: 2,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:material_ui/material_ui.dart';

/// Bento card shared by every section of the athlete detail page: colored
/// bar + title (+ optional [trailing]) on top, then [child].
class AthleteSectionCard extends StatelessWidget {
  final String title;
  final Color barColor;
  final Widget? trailing;
  final Widget child;

  const AthleteSectionCard({
    super.key,
    required this.title,
    required this.barColor,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      radius: AppRadius.xxl,
      padding: const EdgeInsets.all(16),
      shadows: AppShadows.bento,
      borderColor: AppColors.surface,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 20,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

/// Tinted rounded box nested inside an [AthleteSectionCard].
class AthleteInnerSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  const AthleteInnerSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.outline, width: 0.8),
      ),
      child: child,
    );
  }
}

/// Small "ویرایش" pill in a section header. [onTap] == null dims it.
class AthleteEditChip extends StatelessWidget {
  final VoidCallback? onTap;
  final Color foreground;
  final Color background;
  final String semanticLabel;

  const AthleteEditChip({
    super.key,
    required this.onTap,
    required this.foreground,
    required this.background,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: PressableScale(
        onTap: onTap,
        semanticLabel: semanticLabel,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(
                icon: AppIcons.edit,
                size: 14,
                color: foreground,
                strokeWidth: 2.2,
              ),
              const SizedBox(width: 6),
              Text(
                'ویرایش',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: foreground,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Square-ish tinted tile hosting a small icon (info rows, metric tiles).
class AthleteIconTile extends StatelessWidget {
  final Widget icon;
  final Color background;
  final double size;

  const AthleteIconTile({
    super.key,
    required this.icon,
    required this.background,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: icon,
    );
  }
}

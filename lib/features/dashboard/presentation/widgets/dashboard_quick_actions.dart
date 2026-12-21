import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/features/athlete/presentation/widgets/create_athlete_sheet.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/create_program_sheet.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The two primary actions under the hero: "create program" (gradient,
/// 7/12 width) and "add athlete" (outlined, 5/12 width). Each opens its
/// quick-create bottom sheet.
class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({super.key});

  Future<void> _createProgram(BuildContext context) async {
    final created = await CreateProgramSheet.show(context);
    if (created == null || !context.mounted) return;

    context.pushNamed(
      AppRouteNames.workoutProgramDetail,
      pathParameters: {'programId': created.id},
      extra: created,
    );
  }

  Future<void> _createAthlete(BuildContext context) =>
      CreateAthleteSheet.show(context);

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 6,
            child: _PrimaryAction(
              title: 'ساخت برنامه',
              subtitle: 'طراحی تمرین جدید',
              icon: AppIcons.calendarAdd,
              onTap: () => _createProgram(context),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: _SecondaryAction(
              title: 'افزودن ورزشکار',
              subtitle: 'ثبت شاگرد جدید',
              icon: AppIcons.personAdd,
              onTap: () => _createAthlete(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  final String title;
  final String subtitle;
  final AppIconData icon;
  final VoidCallback onTap;

  const _PrimaryAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: '$title، $subtitle',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: AppColors.ctaGradient,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.orangeAura,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onPrimary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 10.5,
                      color: AppColors.onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppRadius.button),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              child: AppIcon(
                icon: icon,
                size: 20,
                color: AppColors.onPrimary,
                strokeWidth: 2.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondaryAction extends StatelessWidget {
  final String title;
  final String subtitle;
  final AppIconData icon;
  final VoidCallback onTap;

  const _SecondaryAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: '$title، $subtitle',
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.65),
            width: 1.8,
          ),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentDark,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accentSoft,
                borderRadius: BorderRadius.circular(AppRadius.md + 2),
              ),
              child: AppIcon(
                icon: icon,
                size: 16,
                color: AppColors.accentDark,
                strokeWidth: 2.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

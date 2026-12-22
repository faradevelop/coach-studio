import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_status_chip.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:material_ui/material_ui.dart';

/// Identity card: gradient-ring avatar with a status dot, full name and the
/// active / archived chip, on a soft pastel background.
class AthleteProfileHeaderCard extends StatelessWidget {
  final Athlete athlete;

  const AthleteProfileHeaderCard({super.key, required this.athlete});

  static const double _radius = 28;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(_radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: AppShadows.hero,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            const Positioned.fill(child: _Background()),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _Avatar(isArchived: athlete.isArchived),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          athlete.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 6),
                        AppStatusChip(
                          label: athlete.isArchived ? 'بایگانی‌شده' : 'فعال',
                          type: athlete.isArchived
                              ? AppStatusType.warning
                              : AppStatusType.success,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final bool isArchived;

  const _Avatar({required this.isArchived});

  static const double _size = 64;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary,
                    AppColors.primaryLight,
                    AppColors.accent,
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const AppIcon(
                  icon: AppIcons.personOutline,
                  size: 30,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          Positioned(
            left: -3,
            bottom: -3,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isArchived ? AppColors.textMuted : AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Background extends StatelessWidget {
  const _Background();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.hardEdge,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.surface,
                AppColors.primarySoft.withValues(alpha: 0.45),
                AppColors.accentSoft.withValues(alpha: 0.45),
              ],
              stops: const [0, 0.6, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.76, -0.5),
              radius: 1.0,
              colors: [
                AppColors.primaryLight.withValues(alpha: 0.35),
                AppColors.primaryLight.withValues(alpha: 0),
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.8, 0.8),
              radius: 0.9,
              colors: [
                AppColors.accent.withValues(alpha: 0.28),
                AppColors.accent.withValues(alpha: 0),
              ],
            ),
          ),
        ),
        Positioned(
          left: -24,
          bottom: -24,
          child: IgnorePointer(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

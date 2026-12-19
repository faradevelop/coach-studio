import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_spacing.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_mini_button.dart';
import 'package:coach_studio/core/widgets/display/app_info_chip.dart';
import 'package:coach_studio/core/widgets/display/app_status_chip.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Exercise list card: name, equipment and body part.
/// [onEdit] (admin) shows the edit button; [onTap] opens the detail page.
class ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  const ExerciseCard({
    super.key,
    required this.exercise,
    this.onTap,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final equipment = exercise.equipment?.displayName;
    final bodyPart = exercise.bodyPart?.label;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: AppSurface(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: AppSpacing.md,
        ),
        child: Row(
          children: [
            const _ExerciseImage(),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          exercise.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (!exercise.isActive) ...[
                        const SizedBox(width: 6),
                        const AppStatusChip(
                          label: 'غیرفعال',
                          type: AppStatusType.warning,
                        ),
                      ],
                      const Spacer(),
                      if (onEdit != null)
                        AppMiniButton(
                          color: AppColors.textPrimary.withValues(alpha: 0.18),
                          icon: Padding(
                            padding: const EdgeInsets.all(3),
                            child: HugeIcon(
                              icon: HugeIcons.strokeRoundedEdit03,
                              size: 18,
                              color: AppColors.textPrimary.withValues(
                                alpha: 0.9,
                              ),
                            ),
                          ),
                          onTap: onEdit!,
                        ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  _InfoRow(
                    icon: HugeIcons.strokeRoundedDumbbell01,
                    text: equipment ?? 'بدون وسیله',
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: HugeIcons.strokeRoundedWorkoutStretching,
                    text: bodyPart ?? '—',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final List<List<dynamic>> icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        HugeIcon(
          icon: icon,
          size: 16,
          color: AppColors.accentDark,
          strokeWidth: 2,
        ),
        const SizedBox(width: 4),
        Flexible(child: AppInfoChip.plain(text: text)),
      ],
    );
  }
}

/// The Backend has no exercise images: a fixed placeholder is shown.
class _ExerciseImage extends StatelessWidget {
  const _ExerciseImage();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outline),
      ),
      child: const Icon(
        Icons.fitness_center_rounded,
        size: 30,
        color: AppColors.primary,
      ),
    );
  }
}

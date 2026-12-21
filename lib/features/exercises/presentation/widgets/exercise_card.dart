import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_info_chip.dart';
import 'package:coach_studio/core/widgets/display/app_status_chip.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Exercise list card: icon tile (start) · name / equipment / body part ·
/// optional menu button.
///
/// The whole card is tappable ([onTap] opens the detail page). [onMenuTap] is
/// non-null for admins only; for coaches no menu button is rendered.
class ExerciseCard extends StatelessWidget {
  /// Grid item height: card content + its own 6 + 6 vertical margin.
  static const double extent = 120;

  final Exercise exercise;
  final VoidCallback onTap;
  final VoidCallback? onMenuTap;

  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.onTap,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: AppSurface(
        onTap: onTap,
        radius: AppRadius.xxl,
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Fills the column height; width follows (square).
            const AspectRatio(aspectRatio: 1, child: _IconTile()),
            const SizedBox(width: 14),
            Expanded(child: _Info(exercise: exercise)),
            if (onMenuTap != null) ...[
              const SizedBox(width: 8),
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: _MenuButton(onTap: onMenuTap!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final Exercise exercise;

  const _Info({required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                exercise.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (!exercise.isActive) ...[
              const SizedBox(width: 6),
              const AppStatusChip(
                label: 'بایگانی',
                type: AppStatusType.warning,
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        _InfoRow(
          icon: HugeIcons.strokeRoundedDumbbell01,
          text: exercise.equipment?.displayName ?? 'بدون وسیله',
        ),
        const SizedBox(height: 6),
        _InfoRow(
          icon: HugeIcons.strokeRoundedWorkoutStretching,
          text: exercise.bodyPart?.label ?? '—',
        ),
      ],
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

/// Sky tile with a soft disc and one centered icon (design's badge, no SVG).
class _IconTile extends StatelessWidget {
  const _IconTile();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.accentSoft.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Center(
          child: Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accent.withValues(alpha: 0.28),
            ),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedDumbbell01,
              size: 28,
              color: AppColors.primary,
              strokeWidth: 2,
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final VoidCallback onTap;

  const _MenuButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: 'گزینه‌های حرکت',
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.surfaceVariant,
          shape: BoxShape.circle,
        ),
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedMoreHorizontal,
          size: 18,
          color: AppColors.textSecondary,
          strokeWidth: 2,
        ),
      ),
    );
  }
}

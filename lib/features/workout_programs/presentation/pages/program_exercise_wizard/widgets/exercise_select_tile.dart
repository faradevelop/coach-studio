import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_info_chip.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:material_ui/material_ui.dart';

class ExerciseSelectTile extends StatelessWidget {
  final Exercise exercise;
  final bool isSelected;

  const ExerciseSelectTile({
    super.key,
    required this.exercise,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Tap handling stays with the caller (GestureDetector in the list).
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySoft.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.lg + 4),
        border: Border.all(
          color: isSelected ? AppColors.accentDark : AppColors.secondarySoft,
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: _ExerciseInfo(exercise: exercise, isSelected: isSelected),
          ),
          _SelectionIndicator(isSelected: isSelected),
        ],
      ),
    );
  }
}

class _SelectionIndicator extends StatelessWidget {
  final bool isSelected;

  const _SelectionIndicator({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? AppColors.accentDark : AppColors.surface,
        border: Border.all(
          color: isSelected ? AppColors.accentDark : AppColors.disabled,
          width: 1.4,
        ),
      ),
      child: isSelected
          ? const AppIcon(icon: AppIcons.check, size: 16, color: Colors.white)
          : null,
    );
  }
}

class _ExerciseInfo extends StatelessWidget {
  final Exercise exercise;
  final bool isSelected;

  const _ExerciseInfo({required this.exercise, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          exercise.name,
          style: AppTextStyles.titleMedium.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            AppIcon(
              icon: AppIcons.fire,
              size: 14,
              color: AppColors.accentDark,
              strokeWidth: 2,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: exercise.primaryMuscles.map((muscle) {
                  return AppInfoChip(
                    text: muscle.displayName,
                    compact: true,
                    backgroundColor: AppColors.accentSoft,
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

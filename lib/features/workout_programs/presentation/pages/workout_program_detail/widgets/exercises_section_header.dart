import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_exercise_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_exercise_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// "تمرین‌ها" title + block count of [selectedDay] + the "new exercise"
/// action. The count is read from [ProgramExerciseCubit] so only this chip
/// rebuilds when the list changes.
class ExercisesSectionHeader extends StatelessWidget {
  final int selectedDay;
  final VoidCallback onAddPressed;

  const ExercisesSectionHeader({
    super.key,
    required this.selectedDay,
    required this.onAddPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ),
        Text(
          'تمرین‌ها',
          style: AppTextStyles.titleMedium.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 8),
        BlocSelector<ProgramExerciseCubit, ProgramExerciseState, int?>(
          selector: (state) => state is ProgramExerciseLoaded
              ? state.exercises
                    .where((e) => e.programExercise.day == selectedDay)
                    .length
              : null,
          builder: (context, count) {
            if (count == null) return const SizedBox.shrink();
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.outline.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                '${count.persianNumber} بلوک',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            );
          },
        ),
        const Spacer(),
        PressableScale(
          onTap: onAddPressed,
          semanticLabel: 'تمرین جدید',
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              gradient: AppColors.ctaGradient,
              borderRadius: BorderRadius.circular(AppRadius.md + 4),
              boxShadow: AppShadows.orangeAura,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(
                  icon: AppIcons.taskAdd,
                  size: 18,
                  color: AppColors.onPrimary,
                  strokeWidth: 2.3,
                ),
                const SizedBox(width: 6),
                Text(
                  'تمرین جدید',
                  style: AppTextStyles.button.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

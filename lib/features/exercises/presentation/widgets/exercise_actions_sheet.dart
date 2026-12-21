import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/sheets/app_action_row.dart';
import 'package:coach_studio/core/widgets/sheets/app_bottom_sheet_frame.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

enum ExerciseAction { edit, toggleActive }

/// Admin-only menu of one exercise. Pure UI: resolves to the chosen
/// [ExerciseAction] (or null when dismissed); the flow lives in
/// `ExerciseActions`.
///
/// Archive / restore is offered for dataset exercises only (the Backend
/// accepts a partial update only for them).
class ExerciseActionsSheet extends StatelessWidget {
  final Exercise exercise;

  const ExerciseActionsSheet({super.key, required this.exercise});

  static Future<ExerciseAction?> show(BuildContext context, Exercise exercise) {
    return AppBottomSheetFrame.show<ExerciseAction>(
      context: context,
      builder: (_) => ExerciseActionsSheet(exercise: exercise),
    );
  }

  @override
  Widget build(BuildContext context) {
    void pick(ExerciseAction a) => Navigator.of(context).pop(a);

    return AppBottomSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            exercise.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleMedium.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          AppActionRow(
            icon: HugeIcons.strokeRoundedEdit02,
            iconColor: AppColors.accentDark,
            label: 'ویرایش مشخصات حرکت',
            showChevron: true,
            onTap: () => pick(ExerciseAction.edit),
          ),
          if (exercise.isFromDataset) ...[
            const SizedBox(height: 10),
            exercise.isActive
                ? AppActionRow(
                    icon: HugeIcons.strokeRoundedArchiveArrowDown,
                    iconColor: AppColors.rose,
                    label: 'بایگانی حرکت',
                    tone: AppActionRowTone.danger,
                    onTap: () => pick(ExerciseAction.toggleActive),
                  )
                : AppActionRow(
                    icon: HugeIcons.strokeRoundedArchiveArrowUp,
                    iconColor: AppColors.accentDark,
                    label: 'بازگردانی حرکت',
                    onTap: () => pick(ExerciseAction.toggleActive),
                  ),
          ],
        ],
      ),
    );
  }
}

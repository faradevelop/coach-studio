import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_status_chip.dart';
import 'package:coach_studio/core/widgets/sheets/app_action_row.dart';
import 'package:coach_studio/core/widgets/sheets/app_bottom_sheet_frame.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/program_exercise_details.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/training_system.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// What the user picked in [ProgramExerciseActionsSheet].
enum ProgramExerciseAction { edit, move, delete }

/// Action menu of one exercise block (opened from the card's "more" button).
///
/// Pure UI: it only resolves to the chosen [ProgramExerciseAction] (or `null`
/// when dismissed). It lives on the root navigator, so it must not read any
/// Cubit; the flow lives in `ProgramExerciseActions`.
class ProgramExerciseActionsSheet extends StatelessWidget {
  final ProgramExerciseDetails details;

  /// "Move to another day" only makes sense with more than one day.
  final bool canMove;

  const ProgramExerciseActionsSheet({
    super.key,
    required this.details,
    required this.canMove,
  });

  static Future<ProgramExerciseAction?> show(
    BuildContext context, {
    required ProgramExerciseDetails details,
    required bool canMove,
  }) {
    return AppBottomSheetFrame.show<ProgramExerciseAction>(
      context: context,
      builder: (_) =>
          ProgramExerciseActionsSheet(details: details, canMove: canMove),
    );
  }

  @override
  Widget build(BuildContext context) {
    void pick(ProgramExerciseAction action) =>
        Navigator.of(context).pop(action);

    return AppBottomSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(details: details),
          const SizedBox(height: 18),
          AppActionRow(
            icon: HugeIcons.strokeRoundedEdit02,
            iconColor: AppColors.accentDark,
            label: 'ویرایش تمرین',
            showChevron: true,
            onTap: () => pick(ProgramExerciseAction.edit),
          ),
          if (canMove) ...[
            const SizedBox(height: 10),
            AppActionRow(
              icon: HugeIcons.strokeRoundedArrowDataTransferHorizontal,
              iconColor: AppColors.accentDark,
              label: 'انتقال به روز دیگر',
              showChevron: true,
              onTap: () => pick(ProgramExerciseAction.move),
            ),
          ],
          const SizedBox(height: 10),
          AppActionRow(
            icon: HugeIcons.strokeRoundedDelete02,
            iconColor: AppColors.rose,
            label: 'حذف تمرین',
            tone: AppActionRowTone.danger,
            onTap: () => pick(ProgramExerciseAction.delete),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final ProgramExerciseDetails details;

  const _Header({required this.details});

  @override
  Widget build(BuildContext context) {
    final exercise = details.programExercise;
    final isSuperset = exercise.trainingSystem == TrainingSystem.superSet;
    final title = details.items.map((i) => i.exercise.name).join('  +  ');
    final summary = 'روز ${exercise.day}   •   ${exercise.sets} ست'
        .persianNumber;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                summary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        AppStatusChip(
          label: exercise.trainingSystem.label,
          type: isSuperset ? AppStatusType.warning : AppStatusType.info,
        ),
      ],
    );
  }
}

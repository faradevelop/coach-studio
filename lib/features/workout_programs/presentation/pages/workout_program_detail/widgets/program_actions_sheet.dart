import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_status_chip.dart';
import 'package:coach_studio/core/widgets/sheets/app_action_row.dart';
import 'package:coach_studio/core/widgets/sheets/app_bottom_sheet_frame.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// What the user picked in [ProgramActionsSheet].
enum ProgramAction { assign, edit, copy, delete }

/// Action menu of one program (opened from the card's "more" button).
///
/// Only offers what is allowed for the program:
///  * assign — drafts (templates) only;
///  * delete — programs that are not assigned to an athlete.
///
/// Resolves to the chosen [ProgramAction], or `null` when dismissed.
class ProgramActionsSheet extends StatelessWidget {
  final WorkoutProgram program;

  const ProgramActionsSheet({super.key, required this.program});

  static Future<ProgramAction?> show(
    BuildContext context,
    WorkoutProgram program,
  ) {
    return AppBottomSheetFrame.show<ProgramAction>(
      context: context,
      builder: (_) => ProgramActionsSheet(program: program),
    );
  }

  bool get _canAssign => program.isTemplate;
  bool get _canDelete => program.athleteId == null;

  @override
  Widget build(BuildContext context) {
    void pick(ProgramAction action) => Navigator.of(context).pop(action);

    return AppBottomSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(program: program),
          const SizedBox(height: 18),
          if (_canAssign) ...[
            AppActionRow(
              icon: HugeIcons.strokeRoundedUserAdd02,
              iconColor: AppColors.accentDark,
              label: 'اختصاص به ورزشکار',
              showChevron: true,
              onTap: () => pick(ProgramAction.assign),
            ),
            const SizedBox(height: 10),
          ],
          AppActionRow(
            icon: HugeIcons.strokeRoundedEdit02,
            iconColor: AppColors.accentDark,
            label: 'جزئیات و ویرایش برنامه',
            showChevron: true,
            onTap: () => pick(ProgramAction.edit),
          ),
          const SizedBox(height: 10),
          AppActionRow(
            icon: HugeIcons.strokeRoundedCopy01,
            iconColor: AppColors.accentDark,
            label: 'ساخت کپی از برنامه',
            showChevron: true,
            onTap: () => pick(ProgramAction.copy),
          ),
          if (_canDelete) ...[
            const SizedBox(height: 10),
            AppActionRow(
              icon: HugeIcons.strokeRoundedDelete02,
              iconColor: AppColors.rose,
              label: 'حذف برنامه',
              tone: AppActionRowTone.danger,
              onTap: () => pick(ProgramAction.delete),
            ),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final WorkoutProgram program;

  const _Header({required this.program});

  @override
  Widget build(BuildContext context) {
    final summary =
        '${program.goal.label}   •   ${program.daysPerWeek} روز در هفته'
            .persianNumber;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                program.title,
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
          label: program.isTemplate ? 'پیش‌نویس' : 'اختصاصی',
          type: program.isTemplate ? AppStatusType.warning : AppStatusType.info,
        ),
      ],
    );
  }
}

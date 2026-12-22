import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_status_chip.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/core/widgets/sheets/app_bottom_sheet_frame.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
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
            _ActionRow(
              icon: AppIcons.personAdd,
              iconColor: AppColors.accentDark,
              label: 'اختصاص به ورزشکار',
              tone: _RowTone.neutral,
              showChevron: true,
              onTap: () => pick(ProgramAction.assign),
            ),
            const SizedBox(height: 10),
          ],
          _ActionRow(
            icon: AppIcons.edit,
            iconColor: AppColors.accentDark,
            label: 'جزئیات و ویرایش برنامه',
            tone: _RowTone.neutral,
            showChevron: true,
            onTap: () => pick(ProgramAction.edit),
          ),
          const SizedBox(height: 10),
          _ActionRow(
            icon: AppIcons.copy,
            iconColor: AppColors.accentDark,
            label: 'ساخت کپی از برنامه',
            tone: _RowTone.neutral,
            showChevron: true,
            onTap: () => pick(ProgramAction.copy),
          ),
          if (_canDelete) ...[
            const SizedBox(height: 10),
            _ActionRow(
              icon: AppIcons.delete,
              iconColor: AppColors.rose,
              label: 'حذف برنامه',
              tone: _RowTone.danger,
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

enum _RowTone {
  //primary(AppColors.primarySoft, AppColors.primaryDark, AppColors.primary),
  neutral(
    AppColors.secondarySoft,
    AppColors.textPrimary,
    AppColors.textDisabled,
  ),
  danger(AppColors.roseSoft, AppColors.roseDark, AppColors.roseLight);

  final Color background;
  final Color foreground;
  final Color chevron;

  const _RowTone(this.background, this.foreground, this.chevron);
}

class _ActionRow extends StatelessWidget {
  final AppIconData icon;
  final Color iconColor;
  final String label;
  final _RowTone tone;
  final bool showChevron;
  final VoidCallback onTap;

  const _ActionRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.tone,
    required this.onTap,
    this.showChevron = false,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: BorderRadius.circular(AppRadius.lg - 4),
        ),
        child: Row(
          children: [
            AppIcon(icon: icon, size: 20, color: iconColor, strokeWidth: 1.8),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: tone.foreground,
                ),
              ),
            ),
            if (showChevron)
              AppIcon(
                icon: AppIcons.chevronRight,
                size: 22,
                color: tone.chevron,
              ),
          ],
        ),
      ),
    );
  }
}

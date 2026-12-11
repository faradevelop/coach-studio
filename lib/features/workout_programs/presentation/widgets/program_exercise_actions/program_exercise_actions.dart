import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/sheets/app_confirm_bottom_sheet.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/program_exercise_details.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_exercise_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_exercise_actions/move_to_day_sheet.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_exercise_actions/program_exercise_actions_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// User flows of one exercise block (menu → edit / move / delete).
///
/// The sheets are shown on the ROOT navigator, which sits above the
/// `ProgramExerciseCubit` provider, so the cubit is captured from the card's
/// [BuildContext] BEFORE any sheet is opened.
abstract final class ProgramExerciseActions {
  ProgramExerciseActions._();

  static Future<void> showMenu(
    BuildContext context, {
    required WorkoutProgram program,
    required ProgramExerciseDetails details,
    required Map<int, int> dayCounts,
    ValueChanged<int>? onMoved,
  }) async {
    final cubit = context.read<ProgramExerciseCubit>();

    final action = await ProgramExerciseActionsSheet.show(
      context,
      details: details,
      canMove: program.daysPerWeek > 1,
    );
    if (action == null || !context.mounted) return;

    switch (action) {
      case ProgramExerciseAction.edit:
        _edit(context, program, details);
      case ProgramExerciseAction.move:
        await _move(context, cubit, program, details, dayCounts, onMoved);
      case ProgramExerciseAction.delete:
        await _delete(context, cubit, details);
    }
  }

  static void _edit(
    BuildContext context,
    WorkoutProgram program,
    ProgramExerciseDetails details,
  ) {
    context.pushNamed(
      AppRouteNames.editProgramExercise,
      pathParameters: {
        'programId': program.id,
        'programExerciseId': details.programExercise.id,
      },
      extra: details,
    );
  }

  static Future<void> _move(
    BuildContext context,
    ProgramExerciseCubit cubit,
    WorkoutProgram program,
    ProgramExerciseDetails details,
    Map<int, int> dayCounts,
    ValueChanged<int>? onMoved,
  ) async {
    final targetDay = await MoveToDaySheet.show(
      context,
      currentDay: details.programExercise.day,
      totalDays: program.daysPerWeek,
      exerciseCounts: dayCounts,
    );
    if (targetDay == null) return;

    // After a successful move this card leaves the list, so nothing below
    // may touch its context.
    final success = await cubit.moveExerciseToDay(details, targetDay);
    if (!success) {
      sl<AppNotification>().error('انتقال تمرین ناموفق بود.');
      return;
    }

    sl<AppNotification>().success(
      'تمرین به روز ${targetDay.persianNumber} منتقل شد.',
    );
    onMoved?.call(targetDay);
  }

  static Future<void> _delete(
    BuildContext context,
    ProgramExerciseCubit cubit,
    ProgramExerciseDetails details,
  ) async {
    final names = details.items.map((i) => i.exercise.name).join(' + ');

    final confirmed = await AppConfirmBottomSheet.show(
      context: context,
      icon: HugeIcon(
        icon: HugeIcons.strokeRoundedDelete02,
        size: 28,
        color: AppColors.rose,
        strokeWidth: 2,
      ),
      iconBackground: AppColors.roseSoft,
      title: 'حذف تمرین',
      message: TextSpan(
        children: [
          const TextSpan(text: 'تمرین '),
          TextSpan(
            text: '«$names»',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const TextSpan(
            text: ' از برنامه حذف می‌شود و این عملیات قابل بازگشت نیست.',
          ),
        ],
      ),
      confirmText: 'حذف',
      confirmVariant: AppButtonVariant.rose,
    );
    if (!confirmed) return;

    final success = await cubit.deleteExercise(details.programExercise.id);
    if (!success) {
      sl<AppNotification>().error('حذف تمرین ناموفق بود.');
      return;
    }
    sl<AppNotification>().success('تمرین با موفقیت حذف شد.');
  }
}

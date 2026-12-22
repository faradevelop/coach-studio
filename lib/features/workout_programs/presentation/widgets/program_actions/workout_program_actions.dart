import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/sheets/app_confirm_bottom_sheet.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_actions/assign_athlete_sheet.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_actions/copy_program_sheet.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_actions/program_actions_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// User flows of a single program in the programs list (menu → assign /
/// edit / copy / delete). Keeps the list page free of flow details.
///
/// Pass a long-lived [BuildContext] (the page's), not one of a list item:
/// the item may be rebuilt away while a sheet is open.
abstract final class WorkoutProgramActions {
  WorkoutProgramActions._();

  /// Opens the program's detail page (exercises and days editor).
  static void openDetail(BuildContext context, WorkoutProgram program) {
    context.pushNamed(
      AppRouteNames.workoutProgramDetail,
      pathParameters: {'programId': program.id},
      extra: program,
    );
  }

  /// Shows the action menu and runs the chosen flow.
  static Future<void> showMenu(
    BuildContext context,
    WorkoutProgram program,
  ) async {
    final action = await ProgramActionsSheet.show(context, program);
    if (action == null || !context.mounted) return;

    switch (action) {
      case ProgramAction.assign:
        await AssignAthleteSheet.show(context, program);
      case ProgramAction.edit:
        openDetail(context, program);
      case ProgramAction.copy:
        await CopyProgramSheet.show(context, program);
      case ProgramAction.delete:
        await _delete(context, program);
    }
  }

  static Future<void> _delete(
    BuildContext context,
    WorkoutProgram program,
  ) async {
    // Assigned programs can't be deleted (same rule as the Backend).
    if (program.athleteId != null) return;

    final cubit = context.read<WorkoutProgramCubit>();

    final confirmed = await AppConfirmBottomSheet.show(
      context: context,
      icon: AppIcon(
        icon: AppIcons.delete,
        size: 28,
        color: AppColors.rose,
        strokeWidth: 2,
      ),
      iconBackground: AppColors.roseSoft,
      title: 'حذف برنامه',
      message: TextSpan(
        children: [
          const TextSpan(text: 'برنامه '),
          TextSpan(
            text: '«${program.title}»',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const TextSpan(
            text: ' برای همیشه حذف می‌شود و این عملیات قابل بازگشت نیست.',
          ),
        ],
      ),
      confirmText: 'حذف',
      confirmVariant: AppButtonVariant.rose,
    );
    if (!confirmed) return;

    final success = await cubit.deleteProgram(program.id);
    if (!success) {
      sl<AppNotification>().error('حذف برنامه ناموفق بود.');
      return;
    }
    sl<AppNotification>().success('برنامه با موفقیت حذف شد.');
  }
}

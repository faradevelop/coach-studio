import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/sheets/app_confirm_bottom_sheet.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_update.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_cubit.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/exercise_actions_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Admin flows of one exercise (menu → edit / archive / restore).
/// Pass the PAGE's context (it outlives the list item).
abstract final class ExerciseActions {
  ExerciseActions._();

  static Future<void> showMenu(BuildContext context, Exercise exercise) async {
    final cubit = context.read<ExerciseCubit>();

    final action = await ExerciseActionsSheet.show(context, exercise);
    if (action == null || !context.mounted) return;

    switch (action) {
      case ExerciseAction.edit:
        context.pushNamed(
          AppRouteNames.editExercise,
          pathParameters: {'exerciseId': exercise.id},
          extra: exercise,
        );
      case ExerciseAction.toggleActive:
        await _toggleActive(context, cubit, exercise);
    }
  }

  static Future<void> _toggleActive(
    BuildContext context,
    ExerciseCubit cubit,
    Exercise exercise,
  ) async {
    final archiving = exercise.isActive;

    if (archiving) {
      final confirmed = await AppConfirmBottomSheet.show(
        context: context,
        icon: AppIcon(
          icon: AppIcons.archive,
          size: 28,
          color: AppColors.rose,
          strokeWidth: 2,
        ),
        iconBackground: AppColors.roseSoft,
        title: 'بایگانی حرکت',
        message: TextSpan(
          children: [
            const TextSpan(text: 'حرکت '),
            TextSpan(
              text: '«${exercise.name}»',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const TextSpan(
              text:
                  ' بایگانی می‌شود و دیگر برای مربیان قابل انتخاب نخواهد بود. هر زمان قابل بازگردانی است.',
            ),
          ],
        ),
        confirmText: 'بایگانی',
        confirmVariant: AppButtonVariant.rose,
      );
      if (!confirmed) return;
    }

    // The Backend replaces the Persian translation with what is sent, so the
    // current one is passed through unchanged.
    final fa = exercise.translationFor('fa');
    final success = await cubit.updateExercise(
      exercise.id,
      ExerciseUpdate(
        isActive: !archiving,
        nameFa: fa?.name,
        tipsFa: fa?.tips ?? const [],
      ),
    );

    if (!success) {
      sl<AppNotification>().error(
        archiving ? 'بایگانی حرکت ناموفق بود.' : 'بازگردانی حرکت ناموفق بود.',
      );
      return;
    }
    sl<AppNotification>().success(
      archiving ? 'حرکت بایگانی شد.' : 'حرکت بازگردانی شد.',
    );
  }
}

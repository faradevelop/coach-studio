import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_circle_icon_button.dart';
import 'package:coach_studio/core/widgets/dialogs/app_confirm_dialog.dart';
import 'package:coach_studio/core/widgets/feedback/app_error_state.dart';
import 'package:coach_studio/core/widgets/navigation/custom_app_bar.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete_program_assignment.dart';
import 'package:coach_studio/features/athlete/presentation/cubit/athlete_cubit.dart';
import 'package:coach_studio/features/athlete/presentation/cubit/athlete_detail_cubit.dart';
import 'package:coach_studio/features/athlete/presentation/cubit/athlete_detail_state.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/athlete_archive_card.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/athlete_current_program_card.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/athlete_detail_menu_sheet.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/athlete_personal_info_card.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/athlete_physical_info_card.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/athlete_profile_header_card.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/athlete_program_history_card.dart';
import 'package:coach_studio/features/athlete/presentation/widgets/assign_program_dialog.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

class AthleteDetailPage extends StatelessWidget {
  final String athleteId;
  const AthleteDetailPage({super.key, required this.athleteId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AthleteDetailCubit>(
        param1: athleteId,
        param2: context.read<AthleteCubit>(),
      )..load(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocBuilder<AthleteDetailCubit, AthleteDetailState>(
            builder: (context, state) {
              final actions = state is AthleteDetailLoaded
                  ? _AthleteDetailActions(context, state)
                  : null;

              return Column(
                children: [
                  MaxWidthBox(
                    maxWidth: AppContentWidth.detail,
                    child: InnerPagesAppBar(
                      rightButton: actions == null
                          ? null
                          : AppCircleIconButton(
                              label: 'گزینه‌های ورزشکار',
                              onTap: actions.busy ? null : actions.openMenu,
                              child: const Icon(
                                Icons.more_vert_rounded,
                                size: 20,
                                color: AppColors.textPrimary,
                              ),
                            ),
                      title: 'جزئیات ورزشکار',
                    ),
                  ),
                  Expanded(
                    child: switch (state) {
                      AthleteDetailLoading() => Center(
                        child: LoadingAnimationWidget.hexagonDots(
                          color: AppColors.primary,
                          size: 40,
                        ),
                      ),
                      AthleteDetailError() => AppErrorState(
                        onRetry: () =>
                            context.read<AthleteDetailCubit>().load(),
                      ),
                      AthleteDetailLoaded() => SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        child: MaxWidthBox(
                          maxWidth: AppContentWidth.detail,
                          child: _Content(actions: actions!),
                        ),
                      ),
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final _AthleteDetailActions actions;
  const _Content({required this.actions});

  @override
  Widget build(BuildContext context) {
    final athlete = actions.athlete;
    final canEdit = !actions.busy && !athlete.isArchived;
    final previous = actions.state.history.where((h) => !h.isCurrent).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AthleteProfileHeaderCard(athlete: athlete),
        const SizedBox(height: 16),
        AthletePersonalInfoCard(
          athlete: athlete,
          onEdit: canEdit ? actions.edit : null,
        ),
        const SizedBox(height: 16),
        AthletePhysicalInfoCard(
          athlete: athlete,
          onEdit: canEdit ? actions.edit : null,
        ),
        const SizedBox(height: 16),
        if (athlete.currentAssignment case final current?)
          AthleteCurrentProgramCard(
            current: current,
            onView: () => actions.openProgram(current),
            onChange: canEdit ? actions.assign : null,
          )
        else
          AthleteCurrentProgramCard(
            current: null,
            onView: () {},
            onChange: canEdit ? actions.assign : null,
          ),
        const SizedBox(height: 16),
        AthleteProgramHistoryCard(
          items: previous,
          onOpen: actions.openProgram,
        ),
        const SizedBox(height: 16),
        AthleteArchiveCard(
          isArchived: athlete.isArchived,
          isLoading: actions.busy,
          onTap: actions.toggleArchive,
        ),
      ],
    );
  }
}

/// User flows of the page (edit / assign / archive / menu / open program).
/// Built per frame from the BlocBuilder's [context] and the loaded [state].
class _AthleteDetailActions {
  final BuildContext context;
  final AthleteDetailLoaded state;

  _AthleteDetailActions(this.context, this.state);

  Athlete get athlete => state.athlete;
  bool get busy => state.isSubmitting;

  void openProgram(AthleteProgramAssignment a) {
    context.pushNamed(
      AppRouteNames.workoutProgramDetail,
      pathParameters: {'programId': a.programId},
      extra: a.program,
    );
  }

  Future<void> openMenu() async {
    final action = await AthleteDetailMenuSheet.show(
      context,
      isArchived: athlete.isArchived,
    );
    if (action == null || !context.mounted) return;

    switch (action) {
      case AthleteDetailAction.edit:
        await edit();
      case AthleteDetailAction.archive:
      case AthleteDetailAction.restore:
        await toggleArchive();
    }
  }

  Future<void> edit() async {
    final cubit = context.read<AthleteDetailCubit>();
    await context.pushNamed(
      AppRouteNames.editAthlete,
      pathParameters: {'athleteId': athlete.id},
      extra: athlete,
    );
    if (!context.mounted) return;
    cubit.load(silent: true);
  }

  Future<void> assign() async {
    final programCubit = context.read<WorkoutProgramCubit>();
    final programsState = programCubit.state;

    if (programsState is! WorkoutProgramLoaded ||
        programsState.programs.isEmpty) {
      sl<AppNotification>().warning('ابتدا یک برنامه‌ی تمرینی ایجاد کنید.');
      return;
    }

    final result = await showDialog<AssignProgramResult>(
      context: context,
      builder: (_) => AssignProgramDialog(
        programs: programsState.programs,
        replacesCurrent: athlete.currentAssignment != null,
      ),
    );
    if (result == null || !context.mounted) return;

    final error = await context.read<AthleteDetailCubit>().assignProgram(
      result.sourceProgramId,
      result.title,
    );
    if (error != null) {
      sl<AppNotification>().error(error);
      return;
    }
    programCubit.loadPrograms();
    sl<AppNotification>().success('برنامه با موفقیت اختصاص داده شد.');
  }

  Future<void> toggleArchive() async {
    final cubit = context.read<AthleteDetailCubit>();
    final wasArchived = athlete.isArchived;

    if (!wasArchived) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AppConfirmDialog(
          destructive: true,
          color: AppColors.error,
          icon: const Icon(
            Icons.archive_rounded,
            size: 22,
            color: AppColors.error,
          ),
          title: 'بایگانی ورزشکار',
          message:
              'ورزشکار «${athlete.fullName}» بایگانی می‌شود. اطلاعات او حذف نخواهد شد و هر زمان قابل بازگردانی است.',
          confirmText: 'بایگانی',
        ),
      );
      if (ok != true) return;
    }

    final error = wasArchived ? await cubit.restore() : await cubit.archive();
    if (error != null) {
      sl<AppNotification>().error(error);
      return;
    }
    sl<AppNotification>().success(
      wasArchived ? 'ورزشکار بازگردانی شد.' : 'ورزشکار بایگانی شد.',
    );
  }
}

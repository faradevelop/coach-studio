import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/buttons/app_circle_icon_button.dart';
import 'package:coach_studio/core/widgets/feedback/app_error_state.dart';
import 'package:coach_studio/core/widgets/navigation/custom_app_bar.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:coach_studio/core/widgets/sheets/app_confirm_bottom_sheet.dart';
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
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/edit_athlete_personal_sheet.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/edit_athlete_physical_sheet.dart';
import 'package:coach_studio/features/athlete/presentation/widgets/assign_program_sheet.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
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
                              child: const AppIcon(
                                icon: AppIcons.moreVertical,
                                size: 20,
                                color: AppColors.textPrimary,
                              ),
                            ),
                      title: 'اطلاعات ورزشکار',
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
          onEdit: canEdit ? actions.editPersonal : null,
        ),
        const SizedBox(height: 16),
        AthletePhysicalInfoCard(
          athlete: athlete,
          onEdit: canEdit ? actions.editPhysical : null,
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
        AthleteProgramHistoryCard(items: previous, onOpen: actions.openProgram),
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

/// User flows of the page (edit sheets / assign / archive / menu / open
/// program). Built per frame from the BlocBuilder's [context] and the loaded
/// [state].
///
/// Sheets open on the root navigator, ABOVE this page's providers, so they
/// never read a Cubit: they receive a save callback bound to the detail Cubit
/// captured here.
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
      case AthleteDetailAction.editPersonal:
        await editPersonal();
      case AthleteDetailAction.editPhysical:
        await editPhysical();
      case AthleteDetailAction.archive:
      case AthleteDetailAction.restore:
        await toggleArchive();
    }
  }

  Future<void> editPersonal() async {
    final cubit = context.read<AthleteDetailCubit>();
    await EditAthletePersonalSheet.show(
      context,
      athlete: athlete,
      onSave: cubit.updateAthlete,
    );
  }

  Future<void> editPhysical() async {
    final cubit = context.read<AthleteDetailCubit>();
    await EditAthletePhysicalSheet.show(
      context,
      athlete: athlete,
      onSave: cubit.updateAthlete,
    );
  }

  Future<void> assign() async {
    final detailCubit = context.read<AthleteDetailCubit>();
    final programCubit = context.read<WorkoutProgramCubit>();
    final programsState = programCubit.state;

    // Same rule as the programs list: only drafts can be assigned.
    final drafts = programsState is WorkoutProgramLoaded
        ? programsState.programs.where((p) => p.isTemplate).toList()
        : const <WorkoutProgram>[];

    if (drafts.isEmpty) {
      sl<AppNotification>().warning('ابتدا یک برنامه‌ی تمرینی ایجاد کنید.');
      return;
    }

    await AssignProgramSheet.show(
      context,
      athleteName: athlete.fullName,
      programs: drafts,
      replacedProgramTitle: athlete.currentAssignment?.program?.title,
      onAssign: (sourceProgramId, title) async {
        final error = await detailCubit.assignProgram(sourceProgramId, title);
        // The Backend created a new (assigned) program: refresh the list.
        if (error == null) await programCubit.refresh();
        return error;
      },
    );
  }

  Future<void> toggleArchive() async {
    final cubit = context.read<AthleteDetailCubit>();
    final wasArchived = athlete.isArchived;

    if (!wasArchived) {
      final confirmed = await AppConfirmBottomSheet.show(
        context: context,
        icon: const AppIcon(
          icon: AppIcons.archiveOutlined,
          size: 28,
          color: AppColors.rose,
        ),
        iconBackground: AppColors.roseSoft,
        title: 'بایگانی ورزشکار',
        message: TextSpan(
          children: [
            const TextSpan(text: 'ورزشکار '),
            TextSpan(
              text: '«${athlete.fullName}»',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const TextSpan(
              text:
                  ' بایگانی می‌شود. اطلاعات او حذف نخواهد شد و هر زمان قابل بازگردانی است.',
            ),
          ],
        ),
        confirmText: 'بایگانی',
        confirmVariant: AppButtonVariant.rose,
      );
      if (!confirmed) return;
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

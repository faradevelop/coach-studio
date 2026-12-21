import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_spacing.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_status_chip.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/display/empty_state.dart';
import 'package:coach_studio/core/widgets/feedback/app_error_state.dart';
import 'package:coach_studio/features/dashboard/presentation/widgets/dashboard_section_header.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/program_level.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DashboardProgramsOverview extends StatelessWidget {
  const DashboardProgramsOverview({super.key});

  static const int _previewCount = 3;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkoutProgramCubit, WorkoutProgramState>(
      builder: (context, state) {
        final isLoading =
            state is WorkoutProgramInitial || state is WorkoutProgramLoading;
        final hasPrograms =
            state is WorkoutProgramLoaded && state.programs.isNotEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Always visible, in every state.
            DashboardSectionHeader(
              title: 'برنامه‌های اخیر',
              icon: AppIcon(
                icon: AppIcons.history,
                color: AppColors.primary,
                size: 20,
                strokeWidth: 1.5,
              ),
              isActionLoading: isLoading,
              actionLabel: hasPrograms ? 'مشاهده همه' : null,
              onAction: () =>
                  context.goNamed(AppRouteNames.workoutProgramsList),
            ),
            ...switch (state) {
              // The header shows the loading; nothing below it.
              WorkoutProgramInitial() ||
              WorkoutProgramLoading() => const <Widget>[],
              WorkoutProgramError() => [
                const SizedBox(height: AppSpacing.xs),
                AppErrorState(
                  onRetry: () =>
                      context.read<WorkoutProgramCubit>().loadPrograms(),
                ),
              ],
              WorkoutProgramLoaded(:final programs) => [
                const SizedBox(height: AppSpacing.xs),
                programs.isEmpty
                    ? const EmptyState(
                        isTransparent: false,
                        icon: AppIcon(
                          icon: AppIcons.clipboard,
                          size: 36,
                          color: AppColors.primary,
                        ),
                        message: 'برنامه‌ای وجود ندارد!',
                        caption:
                            'با کلیک روی «ساخت برنامه» اولین برنامه را بسازید',
                      )
                    : _OverviewContent(
                        programs: programs,
                        previewCount: _previewCount,
                      ),
              ],
            },
          ],
        );
      },
    );
  }
}

class _OverviewContent extends StatelessWidget {
  final List<WorkoutProgram> programs;
  final int previewCount;

  const _OverviewContent({required this.programs, required this.previewCount});

  /// Icon tones cycle orange → indigo → teal, like the reference board.
  // static const List<Color> _tones = [
  //   AppColors.primary,
  //   AppColors.accent,
  //   AppColors.secondary,
  // ];

  @override
  Widget build(BuildContext context) {
    final preview = programs.take(previewCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < preview.length; i++) ...[
          _ProgramTile(program: preview[i], tone: AppColors.primary),
          if (i < preview.length - 1) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _ProgramTile extends StatelessWidget {
  final WorkoutProgram program;
  final Color tone;

  const _ProgramTile({required this.program, required this.tone});

  int levelCount(ProgramLevel level) => switch (level) {
    ProgramLevel.beginner => 1,
    ProgramLevel.intermediate => 2,
    ProgramLevel.advanced => 3,
  };

  @override
  Widget build(BuildContext context) {
    final programLevelCount = levelCount(program.level);
    return AppSurface(
      radius: AppRadius.xl + 2,
      padding: EdgeInsets.zero,
      child: InkWell(
        hoverColor: Colors.transparent,
        splashColor: tone.withValues(alpha: 0.08),
        highlightColor: Colors.transparent,
        onTap: () => context.pushNamed(
          AppRouteNames.workoutProgramDetail,
          pathParameters: {'programId': program.id},
          extra: program,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.md + 4),
                ),
                child: AppIcon(
                  icon: AppIcons.programs,
                  size: 22,
                  color: tone,
                  strokeWidth: 2,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            program.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        AppStatusChip(
                          label: program.isTemplate ? 'پیش نویس' : 'اختصاصی',
                          type: program.isTemplate
                              ? AppStatusType.warning
                              : AppStatusType.info,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        AppIcon(
                          icon: AppIcons.target,
                          size: 14,
                          color: AppColors.accentDark,
                          strokeWidth: 2,
                        ),
                        SizedBox(width: 4),
                        Text(
                          program.goal.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(width: 14),
                        AppIcon(
                          icon: AppIcons.calendarDays,
                          size: 14.5,
                          color: AppColors.accentDark,
                          strokeWidth: 2,
                        ),
                        SizedBox(width: 4),
                        Text(
                          '${program.daysPerWeek.persianNumber} روز در هفته',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Row(
                      children: List<Widget>.generate(
                        3,
                        (index) => Container(
                          width: 18,
                          height: 3,
                          margin: EdgeInsets.only(left: 2),
                          decoration: BoxDecoration(
                            color: index < programLevelCount
                                ? AppColors.primary
                                : AppColors.outline,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                ),
                child: AppIcon(
                  icon: AppIcons.chevronRight,
                  size: 20,
                  color: AppColors.textDisabled,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

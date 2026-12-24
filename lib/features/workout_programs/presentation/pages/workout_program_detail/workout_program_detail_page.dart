import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_spacing.dart';
import 'package:coach_studio/core/widgets/feedback/app_error_state.dart';
import 'package:coach_studio/core/widgets/feedback/app_loading_indicator.dart';
import 'package:coach_studio/core/widgets/navigation/custom_app_bar.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program_details.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_exercise_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_exercise_state.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_pdf_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_pdf_state.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_state.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/program_exercise_wizard/program_exercise_wizard_sheet.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/workout_program_detail/widgets/exercises_section_header.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/workout_program_detail/widgets/pdf_action_button.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/workout_program_detail/widgets/program_exercises_view.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/workout_program_detail/widgets/program_info_card.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_pdf/program_pdf_flow.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Resolves the program (list state first, then [seedProgram]) and loads
/// its exercises. Rendering lives in [_WorkoutProgramDetailView].
class WorkoutProgramDetailPage extends StatefulWidget {
  final String programId;
  final WorkoutProgram? seedProgram; // optional fast path only

  const WorkoutProgramDetailPage({
    super.key,
    required this.programId,
    this.seedProgram,
  });

  @override
  State<WorkoutProgramDetailPage> createState() =>
      _WorkoutProgramDetailPageState();
}

class _WorkoutProgramDetailPageState extends State<WorkoutProgramDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProgramExerciseCubit>().loadExercises(widget.programId);
  }

  WorkoutProgram? _resolveProgram(WorkoutProgramState state) {
    if (state case WorkoutProgramLoaded(:final programs)) {
      for (final program in programs) {
        if (program.id == widget.programId) return program;
      }
    }
    return widget.seedProgram;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProgramPdfCubit>(),
      child: BlocBuilder<WorkoutProgramCubit, WorkoutProgramState>(
        builder: (context, state) {
          final program = _resolveProgram(state);

          if (program != null) {
            return _WorkoutProgramDetailView(program: program);
          }

          // Distinguish "list still loading" from "genuinely not found"
          // (e.g. deleted elsewhere, or a stale bookmark).
          if (state is WorkoutProgramLoaded) {
            return const _ProgramNotFoundState();
          }

          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: AppLoadingIndicator()),
          );
        },
      ),
    );
  }
}

class _ProgramNotFoundState extends StatelessWidget {
  const _ProgramNotFoundState();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: AppErrorState(
          title: 'برنامه‌ای یافت نشد',
          message: 'این برنامه ممکن است حذف شده باشد.',
          retryLabel: 'بازگشت به لیست برنامه‌ها',
          onRetry: () => context.goNamed(AppRouteNames.workoutProgramsList),
        ),
      ),
    );
  }
}

class _WorkoutProgramDetailView extends StatefulWidget {
  final WorkoutProgram program;

  const _WorkoutProgramDetailView({required this.program});

  @override
  State<_WorkoutProgramDetailView> createState() =>
      _WorkoutProgramDetailViewState();
}

class _WorkoutProgramDetailViewState extends State<_WorkoutProgramDetailView> {
  int _selectedDay = 1;

  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _WorkoutProgramDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.program.id != widget.program.id) {
      _selectedDay = 1;
    }
    if (_selectedDay > widget.program.daysPerWeek) {
      _selectedDay = widget.program.daysPerWeek;
    }
  }

  Future<void> _addExercise() async {
    final day = await ProgramExerciseWizardSheet.show(
      context,
      program: widget.program,
      initialDay: _selectedDay,
    );
    if (day == null || !mounted) return;
    setState(() => _selectedDay = day);
  }

  void _generatePdf() {
    final state = context.read<ProgramExerciseCubit>().state;

    if (state is! ProgramExerciseLoaded || state.exercises.isEmpty) {
      sl<AppNotification>().warning('ابتدا تمرین ایجاد کنید!');
      return;
    }

    ProgramPdfFlow.start(
      context,
      WorkoutProgramDetails(
        program: widget.program,
        exercises: state.exercises,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            MaxWidthBox(
              maxWidth: AppContentWidth.detail,
              child: InnerPagesAppBar(
                rightButton: BlocBuilder<ProgramPdfCubit, ProgramPdfState>(
                  builder: (context, state) => PdfActionButton(
                    enabled: state is! ProgramPdfGenerating,
                    onTap: _generatePdf,
                  ),
                ),
                title: 'جزئیات برنامه',
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 8, bottom: 32),
                child: MaxWidthBox(
                  maxWidth: AppContentWidth.detail,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: ProgramInfoCard(program: widget.program),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: ExercisesSectionHeader(
                          selectedDay: _selectedDay,
                          onAddPressed: _addExercise,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ProgramExercisesView(
                        program: widget.program,
                        selectedDay: _selectedDay,
                        scrollController: _scrollController,
                        onDayChanged: (day) =>
                            setState(() => _selectedDay = day),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'dart:math' as math;

import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/core/widgets/sheets/app_full_height_sheet_frame.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_exercise_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_exercise_wizard_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_exercise_wizard_state.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/program_exercise_wizard/widgets/wizard_configure_step.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/program_exercise_wizard/widgets/wizard_day_system_step.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/program_exercise_wizard/widgets/wizard_select_exercises_step.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/program_exercise_wizard/widgets/wizard_stepper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The add-exercise wizard as a tall bottom sheet (3 steps: day + system,
/// exercise selection, configuration).
///
/// Resolves to the day the exercise was added to, or `null` when the user
/// closed the sheet without saving.
///
/// Closing is deliberate: only the ✕ button closes it. Drag-down and barrier
/// taps are disabled so work in steps 2/3 is not lost by accident, and
/// system / browser Back steps back one step (then closes from step 1).
class ProgramExerciseWizardSheet extends StatelessWidget {
  final WorkoutProgram program;
  final int initialDay;

  const ProgramExerciseWizardSheet({
    super.key,
    required this.program,
    required this.initialDay,
  });

  static Future<int?> show(
    BuildContext context, {
    required WorkoutProgram program,
    required int initialDay,
  }) {
    // The sheet lives on the ROOT navigator, above the Cubit's provider, so
    // the instance is captured here and re-provided inside the sheet.
    final programExerciseCubit = context.read<ProgramExerciseCubit>();

    return AppFullHeightSheetFrame.show<int>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => BlocProvider.value(
        value: programExerciseCubit,
        child: ProgramExerciseWizardSheet(
          program: program,
          initialDay: initialDay,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final day = math.min(
      math.max(initialDay, 1),
      math.max(program.daysPerWeek, 1),
    );

    return BlocProvider(
      create: (ctx) => ProgramExerciseWizardCubit(
        programId: program.id,
        programExerciseCubit: ctx.read<ProgramExerciseCubit>(),
        day: day,
        logger: sl(),
      ),
      child: _WizardBody(program: program),
    );
  }
}

class _WizardBody extends StatelessWidget {
  final WorkoutProgram program;

  const _WizardBody({required this.program});

  @override
  Widget build(BuildContext context) {
    return AppFullHeightSheetFrame(
      heightFactor: 1,
      child:
          BlocBuilder<ProgramExerciseWizardCubit, ProgramExerciseWizardState>(
            builder: (context, state) {
              final cubit = context.read<ProgramExerciseWizardCubit>();

              return PopScope(
                canPop: state.step == WizardStep.day && !state.isSubmitting,
                onPopInvokedWithResult: (didPop, _) {
                  if (didPop || state.isSubmitting) return;
                  cubit.goToPreviousStep();
                },
                child: Column(
                  children: [
                    _WizardHeader(
                      isFirstStep: state.step == WizardStep.day,
                      onBack: state.isSubmitting
                          ? null
                          : () => cubit.goToPreviousStep(),
                      onClose: state.isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                    WizardStepper(step: state.step),
                    const SizedBox(height: 4),
                    Expanded(
                      child: switch (state.step) {
                        WizardStep.day => WizardDaySystemStep(program: program),
                        WizardStep.selectExercises =>
                          const WizardSelectExercisesStep(),
                        WizardStep.configure => const WizardConfigureStep(),
                      },
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }
}

/// Header: leading icon (step 1) or back button (later steps), title with the
/// orange underline, and the close button.
class _WizardHeader extends StatelessWidget {
  final bool isFirstStep;
  final VoidCallback? onBack;
  final VoidCallback? onClose;

  const _WizardHeader({
    required this.isFirstStep,
    required this.onBack,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          if (isFirstStep)
            _RoundButton(
              color: AppColors.primarySoft,
              label: null,
              onTap: null,
              child: Transform.rotate(
                angle: -0.785,
                child: AppIcon(
                  icon: AppIcons.dumbbell,
                  size: 20,
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              ),
            )
          else
            _RoundButton(
              color: AppColors.surfaceVariant,
              label: 'مرحله قبل',
              onTap: onBack,
              child: const AppIcon(
                icon: AppIcons.chevronLeft,
                size: 24,
                color: AppColors.textPrimary,
              ),
            ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'تمرین جدید',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
          _RoundButton(
            color: AppColors.surfaceVariant,
            label: 'بستن',
            onTap: onClose,
            child: const AppIcon(
              icon: AppIcons.close,
              size: 20,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final Color color;
  final String? label;
  final VoidCallback? onTap;
  final Widget child;

  const _RoundButton({
    required this.color,
    required this.label,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final circle = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: child,
    );

    if (label == null) return ExcludeSemantics(child: circle);

    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: PressableScale(onTap: onTap, semanticLabel: label, child: circle),
    );
  }
}

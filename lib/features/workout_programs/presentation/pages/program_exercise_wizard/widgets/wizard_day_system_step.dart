import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/core/widgets/inputs/app_choice_chip_row.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/training_system.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_exercise_wizard_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'training_system_ui.dart';

/// Step 1 of the add-exercise wizard: day + training system.
///
/// The day options are exactly the program's days (1..daysPerWeek); there is
/// no "new day" action here. The systems are a horizontally scrollable list
/// built from `TrainingSystem.values`, so new systems appear automatically.
class WizardDaySystemStep extends StatelessWidget {
  final WorkoutProgram program;

  const WizardDaySystemStep({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProgramExerciseWizardCubit>();
    final state = context.watch<ProgramExerciseWizardCubit>().state;
    final days = List<int>.generate(program.daysPerWeek, (i) => i + 1);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SectionHeader(
                  title: 'روز تمرین',
                  barColor: AppColors.primary,
                  trailing: 'روز ${state.day.persianNumber} انتخاب شد',
                ),
                const SizedBox(height: 14),
                AppChoiceChipRow<int>(
                  options: days,
                  selected: state.day,
                  labelBuilder: (d) => d.persianNumber,
                  onChanged: cubit.setDay,
                ),
                const SizedBox(height: 28),
                const _SectionHeader(
                  title: 'سیستم تمرینی',
                  barColor: AppColors.accent,
                ),
                const SizedBox(height: 14),
                _SystemList(
                  selected: state.trainingSystem,
                  onSelected: cubit.setTrainingSystem,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: AppButton(
            text: 'تایید و مرحله بعد',
            variant: AppButtonVariant.dark,
            onPressed: cubit.goToSelectExercises,
            leftIcon: AppIcon(
              icon: AppIcons.arrowLeft,
              size: 20,
              color: AppColors.onPrimary,
              strokeWidth: 2.2,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color barColor;
  final String? trailing;

  const _SectionHeader({
    required this.title,
    required this.barColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          margin: const EdgeInsetsDirectional.only(end: 8),
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Text(
          title,
          style: AppTextStyles.titleMedium.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        if (trailing != null)
          Text(
            trailing!,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.accentDark,
            ),
          ),
      ],
    );
  }
}

/// Horizontal list of system cards. Two cards fill the row exactly; more
/// systems make it scroll.
class _SystemList extends StatelessWidget {
  static const double _gap = 12;
  static const double _height = 172;

  final TrainingSystem selected;
  final ValueChanged<TrainingSystem> onSelected;

  const _SystemList({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    const systems = TrainingSystem.values;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - _gap) / 2;

        return SizedBox(
          height: _height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: systems.length,
            separatorBuilder: (_, _) => const SizedBox(width: _gap),
            itemBuilder: (_, index) {
              final system = systems[index];
              return _SystemCard(
                system: system,
                width: cardWidth,
                isSelected: system == selected,
                onTap: () => onSelected(system),
              );
            },
          ),
        );
      },
    );
  }
}

class _SystemCard extends StatelessWidget {
  final TrainingSystem system;
  final double width;
  final bool isSelected;
  final VoidCallback onTap;

  const _SystemCard({
    required this.system,
    required this.width,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = system.style;

    return PressableScale(
      onTap: onTap,
      semanticLabel: system.label,
      selected: isSelected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: width,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? style.soft : AppColors.background,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? style.accent : AppColors.outline,
            width: isSelected ? 1.6 : 1,
          ),
          boxShadow: isSelected ? AppShadows.card : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? style.iconTile : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: AppIcon(
                    icon: system.icon,
                    size: 20,
                    color: isSelected
                        ? AppColors.onPrimary
                        : AppColors.textSecondary,
                    strokeWidth: 2,
                  ),
                ),
                const Spacer(),
                if (isSelected)
                  AppIcon(
                    icon: AppIcons.checkCircleOutline,
                    size: 22,
                    color: style.accent,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              system.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleMedium.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                system.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 10.5,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

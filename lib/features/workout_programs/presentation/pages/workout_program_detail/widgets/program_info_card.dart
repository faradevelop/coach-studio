import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_circle_icon_button.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/create_program_sheet.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Pastel summary card of the program: title, goal / level / days chips and
/// the edit button (opens the program sheet in edit mode, without the days
/// picker; days are managed from the day tabs).
class ProgramInfoCard extends StatelessWidget {
  final WorkoutProgram program;

  const ProgramInfoCard({super.key, required this.program});

  static const double _radius = 28;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(_radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: AppShadows.hero,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            const Positioned.fill(child: _Background()),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _TitleBlock(title: program.title)),
                      const SizedBox(width: 12),
                      AppCircleIconButton(
                        label: 'ویرایش برنامه',
                        onTap: () =>
                            CreateProgramSheet.showEdit(context, program),
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedEdit02,
                          size: 16,
                          color: AppColors.accentDark,
                          strokeWidth: 2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoPill(
                        icon: HugeIcons.strokeRoundedTarget02,
                        text: program.goal.label,
                      ),
                      _InfoPill(
                        icon: HugeIcons.strokeRoundedLowSignal,
                        text: program.level.label,
                      ),
                      _InfoPill(
                        icon: HugeIcons.strokeRoundedCalendar03,
                        text:
                            '${program.daysPerWeek.persianNumber} روز در هفته',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Inset hairline (the design's inset white ring).
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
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

class _TitleBlock extends StatelessWidget {
  final String title;

  const _TitleBlock({required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'عنوان برنامه تمرینی',
              style: AppTextStyles.caption.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.title.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  final List<List<dynamic>> icon;
  final String text;

  const _InfoPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadius.md + 2),
        border: Border.all(color: AppColors.outline, width: 0.7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HugeIcon(
            icon: icon,
            size: 15,
            color: AppColors.accentDark,
            strokeWidth: 2,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Peach glow (top-left), sky glow (bottom-right) over a soft diagonal, plus
/// a faint decorative circle. Positions are physical, as in the design.
class _Background extends StatelessWidget {
  const _Background();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.hardEdge,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.surface,
                AppColors.primarySoft.withValues(alpha: 0.45),
                AppColors.accentSoft.withValues(alpha: 0.45),
              ],
              stops: const [0, 0.6, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.76, -0.5),
              radius: 1.0,
              colors: [
                AppColors.primaryLight.withValues(alpha: 0.35),
                AppColors.primaryLight.withValues(alpha: 0),
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.8, 0.8),
              radius: 0.9,
              colors: [
                AppColors.accent.withValues(alpha: 0.28),
                AppColors.accent.withValues(alpha: 0),
              ],
            ),
          ),
        ),
        Positioned(
          left: -30,
          bottom: -36,
          child: IgnorePointer(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.outline.withValues(alpha: 0.7),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

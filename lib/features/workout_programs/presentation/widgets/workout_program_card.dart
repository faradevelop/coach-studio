import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_status_chip.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_emblem.dart';
import 'package:material_ui/material_ui.dart';

/// Program card of the programs list.
///
/// The card itself is NOT tappable by design: the only actions are the
/// "more" menu button ([onMenuTap]) and the "ویرایش" button ([onEditTap]).
class WorkoutProgramCard extends StatelessWidget {
  /// Fixed height the list grid should reserve for one card.
  static const double extent = 216;

  static const int _weekDays = 7;

  final WorkoutProgram program;
  final VoidCallback onMenuTap;
  final VoidCallback onEditTap;

  const WorkoutProgramCard({
    super.key,
    required this.program,
    required this.onMenuTap,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: EdgeInsets.zero,
      radius: AppRadius.xxl,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(22, 16, 16, 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(program: program, onMenuTap: onMenuTap),
                _WeeklyRhythm(daysPerWeek: program.daysPerWeek),
                _Footer(program: program, onEditTap: onEditTap),
              ],
            ),
          ),
          // Slim status strip on the start edge (orange = draft).
          PositionedDirectional(
            start: 0,
            top: 22,
            bottom: 22,
            width: 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: program.isTemplate
                    ? AppColors.primary
                    : AppColors.accentDark,
                borderRadius: const BorderRadiusDirectional.horizontal(
                  end: Radius.circular(AppRadius.full),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Header: emblem · status + title · menu
// ─────────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final WorkoutProgram program;
  final VoidCallback onMenuTap;

  const _Header({required this.program, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ProgramEmblem(),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  program.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                _StatusRow(program: program),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        _MenuButton(onTap: onMenuTap),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  final WorkoutProgram program;

  const _StatusRow({required this.program});

  @override
  Widget build(BuildContext context) {
    final athleteName = program.athleteName;

    return Row(
      children: [
        AppStatusChip(
          label: program.isTemplate
              ? 'پیش‌نویس'
              : ((athleteName != null && athleteName.trim().isNotEmpty)
                    ? athleteName
                    : 'اختصاصی'),
          type: program.isTemplate ? AppStatusType.warning : AppStatusType.info,
          icon: !(program.isTemplate)
              ? AppIcon(
                  icon: AppIcons.person,
                  size: 11,
                  color: AppColors.accent,
                )
              : null,
        ),
        // if (athleteName != null && athleteName.trim().isNotEmpty) ...[
        //   const SizedBox(width: 6),
        //   Flexible(
        //     child: AppStatusChip(
        //       label: athleteName.trim(),
        //       type: AppStatusType.info,
        //       icon: AppIcon(icon:
        //         AppIcons.person,
        //         size: 11,
        //         color: AppColors.accent,
        //       ),
        //     ),
        //   ),
        // ],
      ],
    );
  }
}

class _MenuButton extends StatelessWidget {
  final VoidCallback onTap;

  const _MenuButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: 'گزینه‌های برنامه',
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.surfaceVariant,
          shape: BoxShape.circle,
        ),
        child: AppIcon(
          icon: AppIcons.moreHorizontal,
          size: 20,
          color: AppColors.primary,
          strokeWidth: 2,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Weekly rhythm: "N روز در هفته" + 7-slot bar
// ─────────────────────────────────────────────────────────────────────────

class _WeeklyRhythm extends StatelessWidget {
  final int daysPerWeek;

  const _WeeklyRhythm({required this.daysPerWeek});

  @override
  Widget build(BuildContext context) {
    final activeDays = daysPerWeek.clamp(0, WorkoutProgramCard._weekDays);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppIcon(
              icon: AppIcons.calendar,
              size: 15,
              color: AppColors.accentDark,
              strokeWidth: 2,
            ),
            const SizedBox(width: 6),
            Text(
              '${daysPerWeek.persianNumber} روز در هفته',
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: Row(
            children: [
              for (var day = 0; day < WorkoutProgramCard._weekDays; day++) ...[
                if (day > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: day < activeDays
                          ? AppColors.accent
                          : AppColors.outline,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Footer: goal + level chips · edit button
// ─────────────────────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  final WorkoutProgram program;
  final VoidCallback onEditTap;

  const _Footer({required this.program, required this.onEditTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: _MetaChip(
                        icon: AppIcons.target,
                        iconColor: AppColors.accentDark,
                        background: AppColors.accentSoft.withValues(
                          alpha: 0.85,
                        ),
                        label: program.goal.label,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: _MetaChip(
                        icon: AppIcons.level,
                        iconColor: AppColors.accentDark,
                        background: AppColors.accentSoft.withValues(
                          alpha: 0.85,
                        ),
                        label: program.level.label,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            _EditButton(onTap: onEditTap),
          ],
        ),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  final AppIconData icon;
  final Color iconColor;
  final Color background;
  final String label;

  const _MetaChip({
    required this.icon,
    required this.iconColor,
    required this.background,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon: icon, size: 14, color: iconColor, strokeWidth: 2),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditButton extends StatelessWidget {
  final VoidCallback onTap;

  const _EditButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: 'ویرایش',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.accentSoft,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              icon: AppIcons.edit,
              size: 15,
              color: AppColors.accentDark,
              strokeWidth: 2,
            ),
            const SizedBox(width: 6),
            Text(
              'ویرایش',
              style: AppTextStyles.body.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.accentDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/localization/formatters/app_date_formatter.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete_program_assignment.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/athlete_section_card.dart';
import 'package:material_ui/material_ui.dart';

/// The athlete's running program: summary, assignment metadata and the
/// "view" / "change" actions. Shows an "assign" call to action when the
/// athlete has no program.
///
/// [onChange] (and [onAssign]) are null for archived athletes.
class AthleteCurrentProgramCard extends StatelessWidget {
  final AthleteProgramAssignment? current;
  final VoidCallback onView;
  final VoidCallback? onChange;

  const AthleteCurrentProgramCard({
    super.key,
    required this.current,
    required this.onView,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final assignment = current;

    return AthleteSectionCard(
      title: 'برنامه‌ی فعلی',
      barColor: AppColors.primary,
      trailing: assignment == null ? null : const _RunningBadge(),
      child: assignment == null
          ? _Empty(onAssign: onChange)
          : _Content(
              assignment: assignment,
              onView: onView,
              onChange: onChange,
            ),
    );
  }
}

class _Empty extends StatelessWidget {
  final VoidCallback? onAssign;

  const _Empty({required this.onAssign});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AthleteInnerSurface(
          padding: const EdgeInsets.all(16),
          child: Text(
            'برنامه‌ای اختصاص داده نشده است.',
            textAlign: TextAlign.center,
            style: AppTextStyles.subtitle,
          ),
        ),
        const SizedBox(height: 12),
        _GradientActionButton(
          label: 'اختصاص برنامه',
          icon: const AppIcon(
            icon: AppIcons.addRounded,
            size: 18,
            color: Colors.white,
          ),
          onTap: onAssign,
        ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  final AthleteProgramAssignment assignment;
  final VoidCallback onView;
  final VoidCallback? onChange;

  const _Content({
    required this.assignment,
    required this.onView,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final program = assignment.program;
    // final source =
    //     assignment.sourceProgramTitle ??
    //     (assignment.sourceProgramId == null ? 'حذف شده' : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AthleteInnerSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                program?.title ?? '—',
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  height: 1.4,
                ),
              ),
              if (program != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _Pill(
                      text: program.goal.label,
                      icon: AppIcon(
                        icon: AppIcons.target,
                        size: 13,
                        color: AppColors.accentDark,
                        strokeWidth: 2,
                      ),
                    ),
                    _Pill(
                      text: program.level.label,
                      icon: AppIcon(
                        icon: AppIcons.level,
                        size: 13,
                        color: AppColors.accentDark,
                        strokeWidth: 2,
                      ),
                    ),
                    _Pill(
                      text: '${program.daysPerWeek.persianNumber} روز در هفته',
                      icon: AppIcon(
                        icon: AppIcons.calendar,
                        size: 13,
                        color: AppColors.accentDark,
                        strokeWidth: 2,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Divider(
                height: 1,
                color: AppColors.outline.withValues(alpha: 0.9),
              ),
              const SizedBox(height: 10),
              _MetaRow(
                label: 'تاریخ اختصاص',
                value: AppDateFormatter.toPersianDate(
                  assignment.assignedAt,
                ).persianNumber,
                strong: true,
              ),
              // const SizedBox(height: 8),
              // _MetaRow(label: 'برنامه‌ی مبدا', value: source ?? '—'),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: _GradientActionButton(
                label: 'مشاهده برنامه',
                icon: AppIcon(
                  icon: AppIcons.visibility,
                  size: 18,
                  color: Colors.white,
                  strokeWidth: 2.4,
                ),
                onTap: onView,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _OutlinedActionButton(
                label: 'تغییر برنامه',
                icon: const AppIcon(
                  icon: AppIcons.repeat,
                  size: 18,
                  color: AppColors.accentDark,
                ),
                onTap: onChange,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RunningBadge extends StatelessWidget {
  const _RunningBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        'در حال اجرا',
        style: AppTextStyles.caption.copyWith(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: AppColors.primaryDark,
          height: 1.4,
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Widget icon;

  const _Pill({required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 5),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;

  const _MetaRow({
    required this.label,
    required this.value,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body.copyWith(
              fontSize: 12,
              fontWeight: strong ? FontWeight.w800 : FontWeight.w700,
              color: strong ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Orange gradient CTA (48px). `onTap == null` dims it.
class _GradientActionButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback? onTap;

  const _GradientActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: PressableScale(
        onTap: onTap,
        semanticLabel: label,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppColors.ctaGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: onTap == null ? null : AppShadows.orangeAura,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.button.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onPrimary,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White button with a sky outline (46px). `onTap == null` dims it.
class _OutlinedActionButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback? onTap;

  const _OutlinedActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: PressableScale(
        onTap: onTap,
        semanticLabel: label,
        child: Container(
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.accent.withValues(alpha: 0.75),
              width: 2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.button.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accentDark,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

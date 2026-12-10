import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program_filter.dart';
import 'package:material_ui/material_ui.dart';

/// Segmented control (all / draft / assigned) with a live counter per tab.
///
/// Purely presentational: the selected status and the counters come from the
/// caller, and a tap is reported through [onChanged].
class ProgramStatusTabs extends StatelessWidget {
  final ProgramStatusFilter selected;
  final Map<ProgramStatusFilter, int> counts;
  final ValueChanged<ProgramStatusFilter> onChanged;

  const ProgramStatusTabs({
    super.key,
    required this.selected,
    required this.counts,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outline),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          for (final status in ProgramStatusFilter.values) ...[
            if (status != ProgramStatusFilter.values.first)
              const SizedBox(width: 4),
            Expanded(
              child: _Tab(
                status: status,
                count: counts[status] ?? 0,
                isSelected: status == selected,
                onTap: () => onChanged(status),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final ProgramStatusFilter status;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _Tab({
    required this.status,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = status.label;

    return PressableScale(
      onTap: onTap,
      selected: isSelected,
      semanticLabel: '$label، ${count.persianNumber}',
      child: AnimatedContainer(
        width: double.infinity,
        height: double.infinity,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.only(right: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.lg - 2),
        ),
        // Long labels ("اختصاص‌یافته") shrink instead of overflowing.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.onSecondary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 10),
              _CounterPill(
                status: status,
                count: count,
                isSelected: isSelected,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CounterPill extends StatelessWidget {
  final ProgramStatusFilter status;
  final int count;
  final bool isSelected;

  const _CounterPill({
    required this.status,
    required this.count,
    required this.isSelected,
  });

  Color get _background {
    if (isSelected) return Colors.white.withValues(alpha: 0.15);
    return switch (status) {
      ProgramStatusFilter.all => AppColors.surfaceVariant,
      ProgramStatusFilter.template => AppColors.primarySoft,
      ProgramStatusFilter.assigned => AppColors.accentSoft,
    };
  }

  Color get _foreground {
    if (isSelected) return AppColors.onSecondary;
    return switch (status) {
      ProgramStatusFilter.all => AppColors.textSecondary,
      ProgramStatusFilter.template => AppColors.primaryDark,
      ProgramStatusFilter.assigned => AppColors.accentDark,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      width: 22,
      height: 22,
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Align(
        child: Text(
          count.persianNumber,
          style: AppTextStyles.caption.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: _foreground,
            height: 1,
          ),
        ),
      ),
    );
  }
}

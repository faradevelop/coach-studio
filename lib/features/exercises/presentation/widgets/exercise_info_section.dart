import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_info_chip.dart';
import 'package:coach_studio/core/widgets/display/app_status_chip.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:material_ui/material_ui.dart';

/// Read-only presentation of ALL exercise data (admin detail + edit form).
class ExerciseInfoSection extends StatelessWidget {
  final Exercise exercise;
  final bool showTips;

  const ExerciseInfoSection({
    super.key,
    required this.exercise,
    this.showTips = true,
  });

  static String _reasonLabel(String? reason) => switch (reason) {
    'removed_from_dataset' => 'حذف‌شده از دیتاست',
    'manual' => 'غیرفعال‌شده توسط مدیر',
    _ => 'نامشخص',
  };

  @override
  Widget build(BuildContext context) {
    final e = exercise;
    final specs = <String>[
      if (e.category != null) e.category!.label,
      if (e.mechanic != null) e.mechanic!.label,
      if (e.forceType != null) e.forceType!.label,
      e.difficulty.label,
      if (e.equipment != null) e.equipment!.displayName,
      if (e.bodyPart != null) e.bodyPart!.label,
      if (e.isUnilateral) 'یک‌طرفه',
      if (e.met != null) 'MET ${e.met}'.persianNumber,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppStatusChip(
              label: e.isActive ? 'فعال' : 'غیرفعال',
              type: e.isActive ? AppStatusType.success : AppStatusType.warning,
            ),
            AppInfoChip.plain(text: e.isFromDataset ? 'دیتاست' : 'دستی'),
          ],
        ),
        if (!e.isActive) ...[
          const SizedBox(height: 8),
          Text(
            'علت غیرفعال بودن: ${_reasonLabel(e.inactiveReason)}',
            style: AppTextStyles.caption,
          ),
        ],
        const SizedBox(height: 16),
        _Section(
          title: 'مشخصات',
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final s in specs) AppInfoChip.plain(text: s)],
          ),
        ),
        if (e.goals.isNotEmpty)
          _Section(
            title: 'اهداف',
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final g in e.goals) AppInfoChip.plain(text: g.label),
              ],
            ),
          ),
        _Section(
          title: 'عضلات اصلی',
          child: e.primaryMuscles.isEmpty
              ? Text('—', style: AppTextStyles.body)
              : Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in e.primaryMuscles)
                      AppInfoChip.plain(text: m.displayName),
                  ],
                ),
        ),
        if (e.secondaryMuscles.isNotEmpty)
          _Section(
            title: 'عضلات کمکی',
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in e.secondaryMuscles)
                  AppInfoChip.plain(text: m.displayName),
              ],
            ),
          ),
        if (showTips && e.tips.isNotEmpty)
          _Section(
            title: 'نکات',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final tip in e.tips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: AppIcon(
                            icon: AppIcons.circle,
                            size: 5,
                            color: AppColors.accentDark,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(tip, style: AppTextStyles.body)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.label),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

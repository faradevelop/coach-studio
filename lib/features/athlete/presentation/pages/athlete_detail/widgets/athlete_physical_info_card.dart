import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/athlete_section_card.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Height / weight / goal / experience in a 2x2 grid, plus the free-text
/// health notes (injuries, limitations, coach notes) when any exist.
class AthletePhysicalInfoCard extends StatelessWidget {
  final Athlete athlete;
  final VoidCallback? onEdit;

  const AthletePhysicalInfoCard({
    super.key,
    required this.athlete,
    required this.onEdit,
  });

  static String _weight(double w) =>
      w == w.roundToDouble() ? w.toInt().toString() : w.toString();

  @override
  Widget build(BuildContext context) {
    final a = athlete;
    final notes = <(String, String?, Widget)>[
      (
        'آسیب‌دیدگی‌ها',
        a.injuries,
        HugeIcon(
          icon: HugeIcons.strokeRoundedUserWarning02,
          size: 15,
          color: AppColors.accentDark,
        ),
      ),
      // (
      //   'محدودیت‌های جسمی',
      //   a.physicalLimitations,
      //   HugeIcon(
      //     icon: HugeIcons.strokeRoundedStickyNote01,
      //     size: 15,
      //     color: AppColors.accentDark,
      //   ),
      // ),
      (
        'یادداشت مربی',
        a.coachNotes,
        HugeIcon(
          icon: HugeIcons.strokeRoundedStickyNote01,
          size: 15,
          color: AppColors.accentDark,
        ),
      ),
    ].where((n) => n.$2 != null && n.$2!.trim().isNotEmpty).toList();

    return AthleteSectionCard(
      title: 'وضعیت جسمانی',
      barColor: AppColors.accentDark,
      trailing: AthleteEditChip(
        onTap: onEdit,
        foreground: AppColors.accentDark,
        background: AppColors.accentSoft,
        semanticLabel: 'ویرایش وضعیت جسمانی',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'قد',
                  value: a.heightCm?.toString(),
                  unit: 'سانتی‌متر',
                  icon: const Icon(
                    Icons.straighten_rounded,
                    size: 15,
                    color: AppColors.accentDark,
                  ),
                  iconBackground: AppColors.accentSoft,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  label: 'وزن',
                  value: a.weightKg == null ? null : _weight(a.weightKg!),
                  unit: 'کیلوگرم',
                  icon: const Icon(
                    Icons.monitor_weight_outlined,
                    size: 15,
                    color: AppColors.accentDark,
                  ),
                  iconBackground: AppColors.accentSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'هدف',
                  value: a.fitnessGoal?.label,
                  icon: HugeIcon(
                    icon: HugeIcons.strokeRoundedTarget02,
                    size: 15,
                    color: AppColors.accentDark,
                    strokeWidth: 2,
                  ),
                  iconBackground: AppColors.accentSoft,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  label: 'سطح تجربه',
                  value: a.experienceLevel?.label,
                  icon: HugeIcon(
                    icon: HugeIcons.strokeRoundedLowSignal,
                    size: 15,
                    color: AppColors.accentDark,
                    strokeWidth: 2,
                  ),
                  iconBackground: AppColors.accentSoft,
                ),
              ),
            ],
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            AthleteInnerSurface(
              radius: 22,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < notes.length; i++) ...[
                    //if (i > 0) const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notes[i].$1,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),

                        AthleteIconTile(
                          icon: notes[i].$3,
                          background: AppColors.accentSoft,
                          size: 28,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notes[i].$2!.trim(),
                      style: AppTextStyles.body.copyWith(fontSize: 13),
                    ),
                    if (i < notes.length - 1) Divider(height: 22),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String? value;
  final String? unit;
  final Widget icon;
  final Color iconBackground;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconBackground,
    this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.trim().isNotEmpty;

    return AthleteInnerSurface(
      radius: 22,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              AthleteIconTile(icon: icon, background: iconBackground, size: 28),
            ],
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: hasValue ? value!.persianNumber : '—',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                if (hasValue && unit != null)
                  TextSpan(
                    text: '  $unit',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

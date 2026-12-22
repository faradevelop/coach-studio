import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/localization/formatters/app_date_formatter.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete_program_assignment.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/athlete_section_card.dart';
import 'package:material_ui/material_ui.dart';

/// Previous programs. Collapsed it shows only the first one; with more than
/// one item a "نمایش بیشتر" button expands the list in place (and turns into
/// "نمایش کمتر").
class AthleteProgramHistoryCard extends StatefulWidget {
  final List<AthleteProgramAssignment> items;
  final ValueChanged<AthleteProgramAssignment> onOpen;

  const AthleteProgramHistoryCard({
    super.key,
    required this.items,
    required this.onOpen,
  });

  /// How many items stay visible while collapsed.
  static const int collapsedCount = 1;

  @override
  State<AthleteProgramHistoryCard> createState() =>
      _AthleteProgramHistoryCardState();
}

class _AthleteProgramHistoryCardState extends State<AthleteProgramHistoryCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final canExpand = items.length > AthleteProgramHistoryCard.collapsedCount;
    final visible = (_expanded || !canExpand)
        ? items
        : items.take(AthleteProgramHistoryCard.collapsedCount).toList();

    return AthleteSectionCard(
      title: 'سابقه‌ی برنامه‌ها',
      barColor: AppColors.accent,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Text(
          '${items.length.persianNumber} برنامه',
          style: AppTextStyles.caption.copyWith(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            height: 1.4,
          ),
        ),
      ),
      child: items.isEmpty
          ? AthleteInnerSurface(
              padding: const EdgeInsets.all(16),
              child: Text(
                'سابقه‌ای وجود ندارد.',
                textAlign: TextAlign.center,
                style: AppTextStyles.subtitle,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < visible.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _HistoryTile(
                          index: i + 1,
                          item: visible[i],
                          onTap: () => widget.onOpen(visible[i]),
                        ),
                      ],
                    ],
                  ),
                ),
                if (canExpand) ...[
                  const SizedBox(height: 10),
                  _ToggleButton(
                    expanded: _expanded,
                    onTap: () => setState(() => _expanded = !_expanded),
                  ),
                ],
              ],
            ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final int index;
  final AthleteProgramAssignment item;
  final VoidCallback onTap;

  const _HistoryTile({
    required this.index,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final from = AppDateFormatter.toPersianDate(item.assignedAt);
    final to = item.endedAt == null
        ? '—'
        : AppDateFormatter.toPersianDate(item.endedAt!);

    return PressableScale(
      onTap: onTap,
      semanticLabel: item.program?.title ?? 'برنامه قبلی',
      child: AthleteInnerSurface(
        radius: 22,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.outline),
              ),
              child: Text(
                index.persianNumber,
                style: AppTextStyles.body.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.program?.title ?? '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const AppIcon(
                        icon: AppIcons.dateRange,
                        size: 13,
                        color: AppColors.accentDark,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'از   $from   تا   $to'.persianNumber,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // if (item.sourceProgramTitle != null) ...[
                  //   const SizedBox(height: 3),
                  //   Text(
                  //     'مبدا: ${item.sourceProgramTitle}',
                  //     maxLines: 1,
                  //     overflow: TextOverflow.ellipsis,
                  //     style: AppTextStyles.caption.copyWith(
                  //       fontSize: 10.5,
                  //       fontWeight: FontWeight.w700,
                  //       color: AppColors.accentDark,
                  //     ),
                  //   ),
                  // ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const AppIcon(
                icon: AppIcons.chevronRight,
                size: 20,
                color: AppColors.textDisabled,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final bool expanded;
  final VoidCallback onTap;

  const _ToggleButton({required this.expanded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final label = expanded ? 'نمایش کمتر' : 'نمایش بیشتر';

    return PressableScale(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.accentSoft.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppRadius.lg - 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.accentDark,
              ),
            ),
            const SizedBox(width: 4),
            AnimatedRotation(
              turns: expanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: const AppIcon(
                icon: AppIcons.chevronDown,
                size: 20,
                color: AppColors.accentDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

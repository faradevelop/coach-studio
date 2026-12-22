import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/display/app_filter_chip.dart';
import 'package:coach_studio/core/widgets/sheets/single_select_bottom_sheet.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete_filter.dart';
import 'package:material_ui/material_ui.dart';

/// Status / program / order chips under the athlete search field.
///
/// Horizontally scrollable so it never overflows on narrow screens. Each chip
/// opens a [SingleSelectBottomSheet]; picking a row applies the filter
/// immediately and dismissing the sheet changes nothing.
class AthleteFilterBar extends StatelessWidget {
  final AthleteFilter filter;
  final ValueChanged<AthleteFilter> onChanged;

  const AthleteFilterBar({
    super.key,
    required this.filter,
    required this.onChanged,
  });

  // ── Status ────────────────────────────────────────────────────────────

  static const _statusOptions = [
    AthleteStatus.all,
    AthleteStatus.active,
    AthleteStatus.archived,
  ];

  static String _statusSheetLabel(AthleteStatus s) => switch (s) {
    AthleteStatus.all => 'همه ورزشکاران',
    AthleteStatus.active => 'ورزشکاران فعال',
    AthleteStatus.archived => 'ورزشکاران بایگانی‌ شده',
  };

  Future<void> _pickStatus(BuildContext context) async {
    final value = await SingleSelectBottomSheet.show<AthleteStatus>(
      context: context,
      title: 'فیلتر بر اساس وضعیت ورزشکار',
      options: _statusOptions,
      selected: filter.status,
      labelBuilder: _statusSheetLabel,
    );
    if (value != null) onChanged(filter.copyWith(status: value));
  }

  // ── Program ───────────────────────────────────────────────────────────

  _ProgramOption get _currentProgramOption => switch (filter.hasProgram) {
    null => _ProgramOption.all,
    true => _ProgramOption.withProgram,
    false => _ProgramOption.withoutProgram,
  };

  Future<void> _pickProgram(BuildContext context) async {
    final value = await SingleSelectBottomSheet.show<_ProgramOption>(
      context: context,
      title: 'فیلتر بر اساس برنامه',
      options: _ProgramOption.values,
      selected: _currentProgramOption,
      labelBuilder: (o) => o.sheetLabel,
    );
    if (value == null) return;
    onChanged(switch (value) {
      _ProgramOption.all => filter.copyWith(clearHasProgram: true),
      _ProgramOption.withProgram => filter.copyWith(hasProgram: true),
      _ProgramOption.withoutProgram => filter.copyWith(hasProgram: false),
    });
  }

  // ── Order ─────────────────────────────────────────────────────────────

  Future<void> _pickOrder(BuildContext context) async {
    final value = await SingleSelectBottomSheet.show<AthleteOrder>(
      context: context,
      title: 'مرتب‌سازی ورزشکاران',
      options: AthleteOrder.values,
      selected: filter.order,
      labelBuilder: (o) => o.label,
    );
    if (value != null) onChanged(filter.copyWith(order: value));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          SizedBox(width: 20),
          AppFilterChip(
            label: 'وضعیت',
            activeLabel: filter.status.label,
            isActive: filter.status != AthleteStatus.all,
            showChevron: true,
            icon: AppIcon(
              icon: AppIcons.tune,
              size: 16,
              color: filter.status != AthleteStatus.all
                  ? AppColors.accentDark
                  : AppColors.textSecondary,
              strokeWidth: 2,
            ),
            onTap: () => _pickStatus(context),
            onClear: () =>
                onChanged(filter.copyWith(status: AthleteStatus.all)),
          ),
          const SizedBox(width: 8),
          AppFilterChip(
            label: 'برنامه',
            activeLabel: filter.hasProgram == true
                ? 'دارای برنامه'
                : 'بدون برنامه',
            isActive: filter.hasProgram != null,
            showChevron: true,
            icon: AppIcon(
              icon: AppIcons.programs,
              size: 16,
              color: filter.hasProgram != null
                  ? AppColors.accentDark
                  : AppColors.textSecondary,
              strokeWidth: 2,
            ),
            onTap: () => _pickProgram(context),
            onClear: () => onChanged(filter.copyWith(clearHasProgram: true)),
          ),
          const SizedBox(width: 8),
          AppFilterChip(
            label: 'مرتب‌سازی',
            activeLabel: filter.order.label,
            isActive: filter.order != AthleteOrder.nameAsc,
            showChevron: true,
            icon: AppIcon(
              icon: AppIcons.sort,
              size: 16,
              color: filter.order != AthleteOrder.nameAsc
                  ? AppColors.accentDark
                  : AppColors.textSecondary,
              strokeWidth: 2,
            ),
            onTap: () => _pickOrder(context),
            onClear: () =>
                onChanged(filter.copyWith(order: AthleteOrder.nameAsc)),
          ),
          SizedBox(width: 20),
        ],
      ),
    );
  }
}

/// UI-only choice for the "program" filter. `AthleteFilter.hasProgram` is a
/// nullable bool, which can't represent "no selection" inside a generic sheet,
/// so the sheet works with this enum and the bar maps it back.
enum _ProgramOption {
  all,
  withProgram,
  withoutProgram;

  String get sheetLabel => switch (this) {
    _ProgramOption.all => 'همه ورزشکاران',
    _ProgramOption.withProgram => 'دارای برنامه',
    _ProgramOption.withoutProgram => 'بدون برنامه',
  };
}

import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/localization/formatters/app_number_formatter.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/display/app_filter_chip.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/core/widgets/inputs/custom_search_bar.dart';
import 'package:coach_studio/core/widgets/overlays/anchored_dropdown.dart';
import 'package:coach_studio/features/exercises/domain/entities/equipment.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_filter.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';
import 'package:coach_studio/features/exercises/domain/enums/difficulty.dart';
import 'package:coach_studio/features/exercises/domain/enums/exercise_goal.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_filter_cubit.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/grouped_muscle_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum _FilterKind { muscle, equipment, difficulty, goal }

/// Horizontal, scrollable row of filter chips under the exercise search
/// field. Each chip opens a dropdown panel (overlay) and reflects the
/// APPLIED [ExerciseFilter] held by [ExerciseFilterCubit].
///
/// Muscle = primary muscles grouped by body part; equipment = searchable
/// list from the Backend catalog; difficulty / goal = single-select chips.
class ExerciseFilterBar extends StatelessWidget {
  final List<MuscleGroup> availableGroups;
  final List<Equipment> availableEquipment;

  const ExerciseFilterBar({
    super.key,
    required this.availableGroups,
    required this.availableEquipment,
  });

  String? _summaryLabel(List<String> values) {
    if (values.isEmpty) return null;
    if (values.length == 1) return values.first;
    return '${values.first}  + ${(values.length - 1).persianNumber}';
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ExerciseFilterCubit>();

    return BlocBuilder<ExerciseFilterCubit, ExerciseFilter>(
      builder: (context, filter) {
        return AnchoredDropdown(
          builder: (context, dropdown) {
            Widget chip({
              required _FilterKind kind,
              required String label,
              required String? activeLabel,
              required bool isActive,
              required VoidCallback onClear,
              required AnchoredPanelBuilder panel,
            }) {
              return AppFilterChip(
                label: label,
                activeLabel: activeLabel,
                isActive: isActive,
                showChevron: true,
                isOpen: dropdown.openId == kind,
                onTap: () => dropdown.toggle(kind, panel),
                onClear: () {
                  dropdown.close();
                  onClear();
                },
              );
            }

            return SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  _ClearAllButton(
                    active: filter.hasAttributeFilters,
                    onTap: () {
                      dropdown.close();
                      cubit.clearAll();
                    },
                  ),
                  const SizedBox(width: 10),
                  chip(
                    kind: _FilterKind.muscle,
                    label: 'عضله',
                    activeLabel: _summaryLabel(
                      filter.muscles.map((m) => m.displayName).toList(),
                    ),
                    isActive: filter.muscles.isNotEmpty,
                    onClear: cubit.clearMuscles,
                    panel: (context, close) => _MuscleFilterPanel(
                      groups: availableGroups,
                      initialSelected: filter.muscles,
                      onApply: (muscles) {
                        cubit.applyMuscles(muscles);
                        close();
                      },
                      onCancel: () => close(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  chip(
                    kind: _FilterKind.equipment,
                    label: 'وسیله',
                    activeLabel: filter.equipment?.displayName,
                    isActive: filter.equipment != null,
                    onClear: cubit.clearEquipment,
                    panel: (context, close) => _EquipmentFilterPanel(
                      options: availableEquipment,
                      selected: filter.equipment,
                      onSelected: (value) {
                        cubit.applyEquipment(value);
                        close();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  chip(
                    kind: _FilterKind.difficulty,
                    label: 'سطح',
                    activeLabel: filter.difficulty?.label,
                    isActive: filter.difficulty != null,
                    onClear: cubit.clearDifficulty,
                    panel: (context, close) => _SingleSelectPanel<Difficulty>(
                      label: 'سطح',
                      options: Difficulty.values,
                      selected: filter.difficulty,
                      labelBuilder: (d) => d.label,
                      onSelected: (value) {
                        cubit.applyDifficulty(value);
                        close();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  chip(
                    kind: _FilterKind.goal,
                    label: 'هدف',
                    activeLabel: filter.goal?.label,
                    isActive: filter.goal != null,
                    onClear: cubit.clearGoal,
                    panel: (context, close) => _SingleSelectPanel<ExerciseGoal>(
                      label: 'هدف',
                      options: ExerciseGoal.values,
                      selected: filter.goal,
                      labelBuilder: (g) => g.label,
                      onSelected: (value) {
                        cubit.applyGoal(value);
                        close();
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Leading icon of the bar: "clear all" while any chip filter is applied.
class _ClearAllButton extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;

  const _ClearAllButton({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: active ? onTap : null,
      semanticLabel: 'حذف همه فیلترها',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Container(
          width: 30,
          height: 30,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: active ? AppColors.accentDark : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Align(
            alignment: Alignment.center,
            child: AppIcon(
              icon: AppIcons.filter,
              color: active ? AppColors.onSecondary : AppColors.textMuted,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Panels
// ─────────────────────────────────────────────────────────────────────────

/// Single-select options; tapping the selected option clears the filter.
class _SingleSelectPanel<T> extends StatelessWidget {
  final List<T> options;
  final T? selected;
  final String Function(T) labelBuilder;
  final ValueChanged<T?> onSelected;
  final String label;

  const _SingleSelectPanel({
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'فیلتر بر اساس $label',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          const Divider(color: AppColors.disabled),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                _ItemChip(
                  label: labelBuilder(option),
                  isSelected: option == selected,
                  onTap: () => onSelected(option == selected ? null : option),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ItemChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ItemChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color border;
    final Color foreground;

    if (isSelected) {
      background = AppColors.surfaceVariant;
      border = AppColors.accentLight;
      foreground = AppColors.textPrimary;
    } else {
      background = AppColors.surface;
      border = AppColors.outline;
      foreground = AppColors.textSecondary;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border, width: isSelected ? 1.5 : 1.2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

/// Equipment filter: search field + scrollable single-select list. A tap
/// applies at once and closes the dropdown; tapping the selected row clears.
class _EquipmentFilterPanel extends StatefulWidget {
  final List<Equipment> options;
  final Equipment? selected;
  final ValueChanged<Equipment?> onSelected;

  const _EquipmentFilterPanel({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  State<_EquipmentFilterPanel> createState() => _EquipmentFilterPanelState();
}

class _EquipmentFilterPanelState extends State<_EquipmentFilterPanel> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Equipment> get _filtered {
    final q = AppNumberFormatter.toEnglish(_query).trim().toLowerCase();
    if (q.isEmpty) return widget.options;
    return widget.options
        .where(
          (e) =>
              e.displayName.toLowerCase().contains(q) ||
              e.name.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.options.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text('وسیله‌ای یافت نشد', style: AppTextStyles.subtitle),
        ),
      );
    }

    final items = _filtered;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Text(
            'فیلتر بر اساس وسیله',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: CustomSearchBar(
            hint: 'جستجوی وسیله...',
            controller: _controller,
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        const SizedBox(height: 8),
        Flexible(
          child: items.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'وسیله‌ای یافت نشد',
                      style: AppTextStyles.subtitle,
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final item = items[i];
                    final isSelected = item == widget.selected;
                    return _EquipmentTile(
                      label: item.displayName,
                      isSelected: isSelected,
                      onTap: () => widget.onSelected(isSelected ? null : item),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _EquipmentTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _EquipmentTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontSize: 13.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.secondaryDark
                      : AppColors.textPrimary,
                ),
              ),
            ),
            if (isSelected)
              const AppIcon(
                icon: AppIcons.check,
                size: 18,
                color: AppColors.accentDark,
              ),
          ],
        ),
      ),
    );
  }
}

/// Muscle filter (multi-select, grouped by body part). The selection stays
/// local to the panel and is applied only with the button.
class _MuscleFilterPanel extends StatefulWidget {
  final List<MuscleGroup> groups;
  final List<Muscle> initialSelected;
  final ValueChanged<List<Muscle>> onApply;
  final VoidCallback onCancel;

  const _MuscleFilterPanel({
    required this.groups,
    required this.initialSelected,
    required this.onApply,
    required this.onCancel,
  });

  @override
  State<_MuscleFilterPanel> createState() => _MuscleFilterPanelState();
}

class _MuscleFilterPanelState extends State<_MuscleFilterPanel> {
  late List<Muscle> _selected;

  @override
  void initState() {
    super.initState();
    _selected = List<Muscle>.from(widget.initialSelected);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.groups.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text('عضله‌ای یافت نشد', style: AppTextStyles.subtitle),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Text(
            'فیلتر بر اساس عضله‌',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: GroupedMusclePicker(
              groups: widget.groups,
              initialSelected: widget.initialSelected,
              onChanged: (muscles) => _selected = muscles,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.secondary,
                  text: 'لغو',
                  size: AppButtonSize.compact,
                  onPressed: widget.onCancel,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.accent,
                  text: 'اعمال فیلتر',
                  size: AppButtonSize.compact,
                  onPressed: () => widget.onApply(List<Muscle>.from(_selected)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

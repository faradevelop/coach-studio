import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/display/app_filter_chip.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/core/widgets/overlays/anchored_dropdown.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_filter.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';
import 'package:coach_studio/features/exercises/domain/enums/difficulty.dart';
import 'package:coach_studio/features/exercises/domain/enums/equipment.dart';
import 'package:coach_studio/features/exercises/domain/enums/exercise_type.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_filter_cubit.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/grouped_muscle_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

enum _FilterKind { muscle, equipment, difficulty, type }

/// Horizontal, RTL-safe, scrollable row of filter chips shown under the
/// exercise search field.
///
/// Each chip opens a dropdown panel right under the bar (an overlay: it
/// floats over the content below and never pushes it down) and reflects the
/// APPLIED [ExerciseFilter] held by [ExerciseFilterCubit]. The muscle filter
/// matches an exercise's PRIMARY muscles (same rule as the Backend).
///
/// The leading icon is "clear all": it turns to the secondary color while
/// any chip filter is applied and removes all of them when tapped (the
/// search text is kept).
class ExerciseFilterBar extends StatelessWidget {
  final List<MuscleGroup> availableGroups;

  const ExerciseFilterBar({super.key, required this.availableGroups});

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
                      filter.muscles.map((m) => m.name).toList(),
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
                    activeLabel: filter.equipment?.label,
                    isActive: filter.equipment != null,
                    onClear: cubit.clearEquipment,
                    panel: (context, close) => _SingleSelectPanel<Equipment>(
                      label: 'وسیله',

                      options: Equipment.values,
                      selected: filter.equipment,
                      labelBuilder: (e) => e.label,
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
                    kind: _FilterKind.type,
                    label: 'نوع تمرین',
                    activeLabel: filter.type?.label,
                    isActive: filter.type != null,
                    onClear: cubit.clearType,
                    panel: (context, close) => _SingleSelectPanel<ExerciseType>(
                      label: 'نوع تمرین',

                      options: ExerciseType.values,
                      selected: filter.type,
                      labelBuilder: (t) => t.label,
                      onSelected: (value) {
                        cubit.applyType(value);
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

/// Leading icon of the bar. Primary color while nothing is applied; secondary
/// (and tappable: "clear all") while any chip filter is applied.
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
          padding: EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: active ? AppColors.accentDark : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Align(
            alignment: Alignment.center,
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedFilterMailSquare,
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

/// Options of a single-select filter. Tapping an option applies it at once
/// and closes the dropdown; tapping the selected option clears the filter.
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
          Divider(color: AppColors.disabled),
          SizedBox(height: 10),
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

/// Muscle filter (multi-select, grouped). The selection stays local to the
/// panel and is applied only with the button, so toggling chips never fires
/// a request per tap; closing the dropdown otherwise discards it.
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

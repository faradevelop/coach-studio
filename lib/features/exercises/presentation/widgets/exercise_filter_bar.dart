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
      child: SizedBox(
        width: 34,
        height: 34,
        child: Center(
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedFilterMailSquare,
            color: active ? AppColors.secondary : AppColors.primary,
            size: 26,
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

  const _SingleSelectPanel({
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      itemCount: options.length,
      itemBuilder: (_, index) {
        final option = options[index];
        final isSelected = option == selected;
        return _OptionRow(
          label: labelBuilder(option),
          isSelected: isSelected,
          onTap: () => onSelected(isSelected ? null : option),
        );
      },
    );
  }
}

class _OptionRow extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionRow({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: isSelected ? AppColors.secondarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 3,
                      color: isSelected
                          ? AppColors.secondary
                          : AppColors.textSecondary.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 14.5,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? AppColors.secondaryDark
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: AppColors.secondary,
                  ),
              ],
            ),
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

  const _MuscleFilterPanel({
    required this.groups,
    required this.initialSelected,
    required this.onApply,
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
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: GroupedMusclePicker(
              groups: widget.groups,
              initialSelected: widget.initialSelected,
              onChanged: (muscles) => _selected = muscles,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: AppButton(
            text: 'اعمال فیلتر',
            size: AppButtonSize.compact,
            onPressed: () => widget.onApply(List<Muscle>.from(_selected)),
          ),
        ),
      ],
    );
  }
}

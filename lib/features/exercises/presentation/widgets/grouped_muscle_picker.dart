import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';
import 'package:material_ui/material_ui.dart';

/// Muscles grouped by [MuscleGroup]: a title + counter + "select all" pill
/// per group and the muscles as toggle chips.
///
/// Container-agnostic: the same picker lives inside
/// `GroupedMuscleBottomSheet` and inside the exercise filter dropdown. It
/// owns the in-progress selection and reports every change through
/// [onChanged]; applying / cancelling is the host's job. It is not
/// scrollable itself: put it in a scroll view.
///
/// Muscles in [disabledIds] are greyed out and can not be toggled (used to
/// keep primary / secondary muscles disjoint).
class GroupedMusclePicker extends StatefulWidget {
  final List<MuscleGroup> groups;
  final List<Muscle> initialSelected;
  final Set<String> disabledIds;
  final ValueChanged<List<Muscle>> onChanged;

  const GroupedMusclePicker({
    super.key,
    required this.groups,
    required this.initialSelected,
    required this.onChanged,
    this.disabledIds = const {},
  });

  @override
  State<GroupedMusclePicker> createState() => _GroupedMusclePickerState();
}

class _GroupedMusclePickerState extends State<GroupedMusclePicker> {
  late List<Muscle> _selected;

  @override
  void initState() {
    super.initState();
    // A muscle that is disabled here can never stay selected.
    _selected = widget.initialSelected
        .where((m) => !widget.disabledIds.contains(m.id))
        .toList();
  }

  bool _isSelected(Muscle muscle) => _selected.contains(muscle);

  bool _isDisabled(Muscle muscle) => widget.disabledIds.contains(muscle.id);

  List<Muscle> _selectable(MuscleGroup group) =>
      group.muscles.where((m) => !_isDisabled(m)).toList();

  void _notify() => widget.onChanged(List<Muscle>.from(_selected));

  void _toggle(Muscle muscle) {
    if (_isDisabled(muscle)) return;
    setState(() {
      if (_isSelected(muscle)) {
        _selected.remove(muscle);
      } else {
        _selected.add(muscle);
      }
    });
    _notify();
  }

  void _toggleGroup(MuscleGroup group) {
    final selectable = _selectable(group);
    if (selectable.isEmpty) return;

    setState(() {
      final allSelected = selectable.every(_isSelected);
      if (allSelected) {
        _selected.removeWhere(selectable.contains);
      } else {
        for (final muscle in selectable) {
          if (!_isSelected(muscle)) _selected.add(muscle);
        }
      }
    });
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final group in widget.groups) _buildGroup(group)],
    );
  }

  Widget _buildGroup(MuscleGroup group) {
    final selectable = _selectable(group);
    final selectedCount = group.muscles.where(_isSelected).length;
    final allSelected = selectable.isNotEmpty && selectable.every(_isSelected);

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                group.name,
                style: AppTextStyles.titleMedium.copyWith(fontSize: 14),
              ),
              const SizedBox(width: 8),
              Text(
                '${selectedCount.persianNumber}/${group.muscles.length.persianNumber}',
                style: AppTextStyles.caption,
              ),
              const Spacer(),
              if (selectable.isNotEmpty)
                _GroupToggle(
                  allSelected: allSelected,
                  onTap: () => _toggleGroup(group),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final muscle in group.muscles)
                _MuscleChip(
                  label: muscle.name,
                  isSelected: _isSelected(muscle),
                  isDisabled: _isDisabled(muscle),
                  onTap: () => _toggle(muscle),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Select all" / "clear all" pill shown in a group's header.
class _GroupToggle extends StatelessWidget {
  final bool allSelected;
  final VoidCallback onTap;

  const _GroupToggle({required this.allSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: allSelected ? AppColors.secondarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: allSelected ? AppColors.secondary : AppColors.outline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              allSelected
                  ? Icons.check_circle_rounded
                  : Icons.add_circle_outline,
              size: 15,
              color: allSelected
                  ? AppColors.secondaryDark
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              allSelected ? 'لغو انتخاب گروه' : 'انتخاب کل گروه',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: allSelected
                    ? AppColors.secondaryDark
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MuscleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback onTap;

  const _MuscleChip({
    required this.label,
    required this.isSelected,
    required this.isDisabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color border;
    final Color foreground;

    if (isDisabled) {
      background = AppColors.surfaceVariant;
      border = AppColors.outline;
      foreground = AppColors.textDisabled;
    } else if (isSelected) {
      background = AppColors.secondarySoft;
      border = AppColors.secondary;
      foreground = AppColors.secondaryDark;
    } else {
      background = AppColors.surface;
      border = AppColors.outline;
      foreground = AppColors.textPrimary;
    }

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: border,
            width: isSelected && !isDisabled ? 1.5 : 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_spacing.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet for picking muscles, grouped by [MuscleGroup].
///
/// Each group has a title and its muscles as chips. Tapping a chip toggles
/// that muscle; tapping the group's "select all" pill selects every
/// selectable muscle of the group (or clears them if they are all already
/// selected). Muscles listed in [disabledIds] are shown greyed out and can
/// not be toggled (used to keep primary / secondary muscles disjoint).
///
/// Selections live in local state and are reported only through [onApply],
/// so cancelling never changes the caller's applied state.
class GroupedMuscleBottomSheet extends StatefulWidget {
  final String title;
  final List<MuscleGroup> groups;
  final List<Muscle> initialSelected;
  final Set<String> disabledIds;
  final void Function(List<Muscle> selected) onApply;
  final String confirmText;
  final String cancelText;

  const GroupedMuscleBottomSheet({
    super.key,
    required this.title,
    required this.groups,
    required this.initialSelected,
    required this.onApply,
    this.disabledIds = const {},
    this.confirmText = 'تایید',
    this.cancelText = 'لغو',
  });

  static Future<void> show({
    required BuildContext context,
    required String title,
    required List<MuscleGroup> groups,
    required List<Muscle> initialSelected,
    required void Function(List<Muscle> selected) onApply,
    Set<String> disabledIds = const {},
    bool requestFocus = true,
    String confirmText = 'تایید',
    String cancelText = 'لغو',
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      requestFocus: requestFocus,
      backgroundColor: Colors.transparent,
      builder: (_) => GroupedMuscleBottomSheet(
        title: title,
        groups: groups,
        initialSelected: initialSelected,
        disabledIds: disabledIds,
        onApply: onApply,
        confirmText: confirmText,
        cancelText: cancelText,
      ),
    );
  }

  @override
  State<GroupedMuscleBottomSheet> createState() =>
      _GroupedMuscleBottomSheetState();
}

class _GroupedMuscleBottomSheetState extends State<GroupedMuscleBottomSheet> {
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

  void _toggle(Muscle muscle) {
    if (_isDisabled(muscle)) return;
    setState(() {
      if (_isSelected(muscle)) {
        _selected.remove(muscle);
      } else {
        _selected.add(muscle);
      }
    });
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
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Center(
        child: MaxWidthBox(
          maxWidth: AppContentWidth.form,
          alignmentGeometry: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: screenHeight * 0.8),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl),
                ),
                boxShadow: AppShadows.overlay,
              ),
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.outline,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        widget.title,
                        style: AppTextStyles.titleMedium.copyWith(fontSize: 16),
                      ),
                    ),
                  ),
                  const Divider(),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final group in widget.groups)
                            _buildGroup(group),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            text: widget.cancelText,
                            variant: AppButtonVariant.secondary,
                            size: AppButtonSize.compact,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            text: widget.confirmText,
                            size: AppButtonSize.compact,
                            onPressed: () {
                              widget.onApply(List<Muscle>.from(_selected));
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroup(MuscleGroup group) {
    final selectable = _selectable(group);
    final selectedCount = group.muscles.where(_isSelected).length;
    final allSelected =
        selectable.isNotEmpty && selectable.every(_isSelected);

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
              allSelected ? Icons.check_circle_rounded : Icons.add_circle_outline,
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

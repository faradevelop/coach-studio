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
import 'package:coach_studio/features/exercises/presentation/widgets/grouped_muscle_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet for picking muscles, grouped by [MuscleGroup] (the grouped
/// chips themselves are [GroupedMusclePicker]).
///
/// Muscles listed in [disabledIds] are shown greyed out and can not be
/// toggled (used to keep primary / secondary muscles disjoint).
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
  /// Mirror of the picker's selection; only read when applying.
  late List<Muscle> _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelected
        .where((m) => !widget.disabledIds.contains(m.id))
        .toList();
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
                      child: GroupedMusclePicker(
                        groups: widget.groups,
                        initialSelected: widget.initialSelected,
                        disabledIds: widget.disabledIds,
                        onChanged: (muscles) => _selected = muscles,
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
}

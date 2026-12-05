import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/grouped_muscle_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Multi-select field for a list of muscles (an exercise's primary OR
/// secondary muscles). Shows the current selection as removable chips
/// beneath a field that opens [GroupedMuscleBottomSheet] for editing.
/// Muscles in [disabled] can not be picked here (they belong to the other
/// role). Visually matches the shared input theme.
class MuscleSelectorField extends StatefulWidget {
  final String label;
  final String sheetTitle;
  final List<MuscleGroup> groups;
  final List<Muscle> selected;
  final List<Muscle> disabled;
  final ValueChanged<List<Muscle>> onChanged;
  final String? errorText;

  const MuscleSelectorField({
    super.key,
    required this.label,
    required this.sheetTitle,
    required this.groups,
    required this.selected,
    required this.onChanged,
    this.disabled = const [],
    this.errorText,
  });

  @override
  State<MuscleSelectorField> createState() => _MuscleSelectorFieldState();
}

class _MuscleSelectorFieldState extends State<MuscleSelectorField> {
  late final FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _openPicker(BuildContext context) {
    GroupedMuscleBottomSheet.show(
      context: context,
      title: widget.sheetTitle,
      groups: widget.groups,
      initialSelected: widget.selected,
      disabledIds: widget.disabled.map((m) => m.id).toSet(),
      onApply: widget.onChanged,
      requestFocus: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Focus(
          focusNode: _focusNode,
          onFocusChange: (focused) => setState(() => _isFocused = focused),
          child: GestureDetector(
            onTap: () {
              _focusNode.requestFocus();
              _openPicker(context);
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.field),
                border: Border.all(
                  color: widget.errorText != null
                      ? AppColors.error
                      : _isFocused
                      ? AppColors.secondary
                      : AppColors.outline,
                  width: _isFocused ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.selected.isEmpty
                          ? widget.label
                          : '${widget.label} (${widget.selected.length.persianNumber})',
                      style: TextStyle(
                        color: widget.selected.isEmpty
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (widget.selected.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.selected.map((muscle) {
              return _RemovableMuscleChip(
                label: muscle.name,
                onRemove: () {
                  widget.onChanged(
                    widget.selected.where((m) => m.id != muscle.id).toList(),
                  );
                },
              );
            }).toList(),
          ),
        ],
        if (widget.errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            widget.errorText!,
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _RemovableMuscleChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _RemovableMuscleChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(right: 12, left: 6, top: 6, bottom: 6),
      decoration: BoxDecoration(
        color: AppColors.secondarySoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.secondaryDark,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close_rounded,
              size: 16,
              color: AppColors.secondaryDark,
            ),
          ),
        ],
      ),
    );
  }
}

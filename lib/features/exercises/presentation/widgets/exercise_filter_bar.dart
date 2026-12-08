import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/display/app_filter_chip.dart';
import 'package:coach_studio/core/widgets/sheets/multi_select_bottom_sheet.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_filter.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';
import 'package:coach_studio/features/exercises/domain/enums/difficulty.dart';
import 'package:coach_studio/features/exercises/domain/enums/equipment.dart';
import 'package:coach_studio/features/exercises/domain/enums/exercise_type.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_filter_cubit.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/grouped_muscle_bottom_sheet.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Horizontal, RTL-safe, scrollable row of filter chips shown under the
/// exercise search field. Each chip opens a bottom sheet for one filter
/// dimension and reflects the APPLIED [ExerciseFilter] held by
/// [ExerciseFilterCubit]. The muscle filter matches an exercise's PRIMARY
/// muscles (same rule as the Backend).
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
        return SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              HugeIcon(
                icon: HugeIcons.strokeRoundedFilterMailSquare,
                color: AppColors.primary,
                size: 26,
              ),
              SizedBox(width: 10),
              AppFilterChip(
                label: 'عضله',
                activeLabel: _summaryLabel(
                  filter.muscles.map((m) => m.name).toList(),
                ),
                isActive: filter.muscles.isNotEmpty,
                onTap: () => GroupedMuscleBottomSheet.show(
                  context: context,
                  title: 'فیلتر بر اساس عضله',
                  groups: availableGroups,
                  initialSelected: filter.muscles,
                  onApply: cubit.applyMuscles,
                  confirmText: 'اعمال فیلتر',
                ),
                onClear: cubit.clearMuscles,
              ),
              const SizedBox(width: 8),
              AppFilterChip(
                label: 'وسیله',
                activeLabel: filter.equipment?.label,
                isActive: filter.equipment != null,
                onTap: () => MultiSelectBottomSheet.show<Equipment>(
                  context: context,
                  title: 'فیلتر بر اساس وسیله',
                  options: Equipment.values,
                  labelBuilder: (e) => e.label,
                  initialSelected: filter.equipment == null
                      ? []
                      : [filter.equipment!],
                  singleSelect: true,
                  onApply: (s) =>
                      cubit.applyEquipment(s.isEmpty ? null : s.first),
                ),
                onClear: cubit.clearEquipment,
              ),
              const SizedBox(width: 8),
              AppFilterChip(
                label: 'سطح',
                activeLabel: filter.difficulty?.label,
                isActive: filter.difficulty != null,
                onTap: () => MultiSelectBottomSheet.show<Difficulty>(
                  context: context,
                  title: 'فیلتر بر اساس سطح',
                  options: Difficulty.values,
                  labelBuilder: (d) => d.label,
                  initialSelected: filter.difficulty == null
                      ? []
                      : [filter.difficulty!],
                  singleSelect: true,
                  onApply: (selected) => cubit.applyDifficulty(
                    selected.isEmpty ? null : selected.first,
                  ),
                ),
                onClear: cubit.clearDifficulty,
              ),
              const SizedBox(width: 8),
              AppFilterChip(
                label: 'نوع تمرین',
                activeLabel: filter.type?.label,
                isActive: filter.type != null,
                onTap: () => MultiSelectBottomSheet.show<ExerciseType>(
                  context: context,
                  title: 'فیلتر بر اساس نوع تمرین',
                  options: ExerciseType.values,
                  labelBuilder: (t) => t.label,
                  initialSelected: filter.type == null ? [] : [filter.type!],
                  singleSelect: true,
                  onApply: (selected) =>
                      cubit.applyType(selected.isEmpty ? null : selected.first),
                ),
                onClear: cubit.clearType,
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/inputs/custom_search_bar.dart';
import 'package:coach_studio/features/exercises/domain/entities/equipment.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/exercise_filter_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Search field + filter chips (+ optional result counter), shared by the
/// exercise list and the add-exercise wizard so both look identical.
///
/// Requires an `ExerciseFilterCubit` above it (used by [ExerciseFilterBar]).
/// Horizontal padding is the caller's job.
class ExerciseSearchSection extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;
  final List<MuscleGroup> availableGroups;
  final List<Equipment> availableEquipment;

  /// When non-null a "N نتیجه" caption is shown under the chips.
  final int? resultCount;

  const ExerciseSearchSection({
    super.key,
    required this.controller,
    required this.onSearchChanged,
    required this.availableGroups,
    required this.availableEquipment,
    this.resultCount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomSearchBar(
          hint: 'جستجو نام تمرین...',
          controller: controller,
          onChanged: onSearchChanged,
        ),
        const SizedBox(height: 12),
        ExerciseFilterBar(
          availableGroups: availableGroups,
          availableEquipment: availableEquipment,
        ),
        if (resultCount != null) ...[
          const SizedBox(height: 10),
          Text(
            '${resultCount!.persianNumber} نتیجه',
            style: AppTextStyles.caption.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

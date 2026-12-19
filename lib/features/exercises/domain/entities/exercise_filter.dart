import 'package:coach_studio/features/exercises/domain/entities/equipment.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';
import 'package:coach_studio/features/exercises/domain/enums/difficulty.dart';
import 'package:coach_studio/features/exercises/domain/enums/exercise_goal.dart';

/// Currently applied exercise filters. Muscles (primary muscles on the
/// Backend) are multi-select; the others are single-select.
class ExerciseFilter {
  final String search;
  final List<Muscle> muscles;
  final Equipment? equipment;
  final Difficulty? difficulty;
  final ExerciseGoal? goal;

  const ExerciseFilter({
    this.search = '',
    this.muscles = const [],
    this.equipment,
    this.difficulty,
    this.goal,
  });

  bool get isEmpty => search.isEmpty && !hasAttributeFilters;

  /// Chip filters only; the search text has its own field.
  bool get hasAttributeFilters =>
      muscles.isNotEmpty ||
      equipment != null ||
      difficulty != null ||
      goal != null;

  ExerciseFilter copyWith({
    String? search,
    List<Muscle>? muscles,
    Equipment? equipment,
    Difficulty? difficulty,
    ExerciseGoal? goal,
    bool clearEquipment = false,
    bool clearDifficulty = false,
    bool clearGoal = false,
  }) => ExerciseFilter(
    search: search ?? this.search,
    muscles: muscles ?? this.muscles,
    equipment: clearEquipment ? null : (equipment ?? this.equipment),
    difficulty: clearDifficulty ? null : (difficulty ?? this.difficulty),
    goal: clearGoal ? null : (goal ?? this.goal),
  );
}

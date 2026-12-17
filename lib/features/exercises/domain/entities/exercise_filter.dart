import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';
import 'package:coach_studio/features/exercises/domain/enums/difficulty.dart';
import 'package:coach_studio/features/exercises/domain/enums/equipment.dart';
import 'package:coach_studio/features/exercises/domain/enums/exercise_type.dart';

/// Value object describing the currently applied exercise filters.
/// Lives in the domain layer because the filtering rules are expressed in
/// domain terms, independent of any UI.
///
/// Muscle is multi-select (an exercise can target several muscles); equipment,
/// difficulty and type are single-select, mirroring the fact that each
/// exercise carries exactly one value for each.
class ExerciseFilter {
  final String search;
  final List<Muscle> muscles;
  final Equipment? equipment;
  final Difficulty? difficulty;
  final ExerciseType? type;

  const ExerciseFilter({
    this.search = '',
    this.muscles = const [],
    this.equipment,
    this.difficulty,
    this.type,
  });

  bool get isEmpty => search.isEmpty && !hasAttributeFilters;

  /// True when at least one chip filter (muscle / equipment / difficulty /
  /// type) is applied. The search text is deliberately NOT counted: it has
  /// its own field and its own clear action.
  bool get hasAttributeFilters =>
      muscles.isNotEmpty ||
      equipment != null ||
      difficulty != null ||
      type != null;

  ExerciseFilter copyWith({
    String? search,
    List<Muscle>? muscles,
    Equipment? equipment,
    Difficulty? difficulty,
    ExerciseType? type,
    bool clearEquipment = false,
    bool clearDifficulty = false,
    bool clearType = false,
  }) => ExerciseFilter(
    search: search ?? this.search,
    muscles: muscles ?? this.muscles,
    equipment: clearEquipment ? null : (equipment ?? this.equipment),
    difficulty: clearDifficulty ? null : (difficulty ?? this.difficulty),
    type: clearType ? null : (type ?? this.type),
  );
}

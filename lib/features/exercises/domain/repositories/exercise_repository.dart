import 'package:coach_studio/features/exercises/domain/entities/equipment.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_update.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';

/// Every method either completes or throws an [AppException].
abstract class ExerciseRepository {
  /// Server-side search/filter. [muscleSlugs] matches PRIMARY muscles.
  /// [includeInactive] (admin list) also returns deactivated exercises.
  Future<List<Exercise>> searchExercises({
    String? search,
    String? difficulty,
    String? equipmentSlug,
    String? goal,
    List<String>? muscleSlugs,
    bool includeInactive = false,
  });

  Future<Exercise?> getExerciseById(String id);

  /// Admin: only `isActive`, `nameFa`, `tipsFa` can change.
  Future<void> updateExercise(String id, ExerciseUpdate update);

  /// Body parts with their muscles (`/body-parts`), in display order.
  Future<List<MuscleGroup>> getMuscleGroups();

  Future<List<Equipment>> getEquipment();
}

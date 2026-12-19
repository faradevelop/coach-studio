import 'package:coach_studio/core/logger/app_logger.dart';
import 'package:coach_studio/core/network/api_exception.dart';
import 'package:coach_studio/features/exercises/data/datasources/exercise_api_datasource.dart';
import 'package:coach_studio/features/exercises/data/models/exercise_update_model.dart';
import 'package:coach_studio/features/exercises/domain/entities/equipment.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_update.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';
import 'package:coach_studio/features/exercises/domain/repositories/exercise_repository.dart';

class ExerciseApiRepositoryImpl implements ExerciseRepository {
  final ExerciseApiDatasource datasource;
  final AppLogger _logger;

  ExerciseApiRepositoryImpl({required this.datasource, required this._logger});

  @override
  Future<List<Exercise>> searchExercises({
    String? search,
    String? difficulty,
    String? equipmentSlug,
    String? goal,
    List<String>? muscleSlugs,
    bool includeInactive = false,
  }) => _guard('search exercises', () async {
    final models = await datasource.searchExercises(
      search: search,
      difficulty: difficulty,
      equipmentSlug: equipmentSlug,
      goal: goal,
      muscleSlugs: muscleSlugs,
      includeInactive: includeInactive,
    );
    return models.map((m) => m.toEntity()).toList();
  });

  @override
  Future<Exercise?> getExerciseById(String id) =>
      _guard('fetch exercise $id', () async {
        final model = await datasource.getExerciseById(id);
        return model?.toEntity();
      });

  @override
  Future<void> updateExercise(String id, ExerciseUpdate update) => _guard<void>(
    'update exercise $id',
    () => datasource.updateExercise(id, ExerciseUpdateModel.fromEntity(update)),
  );

  @override
  Future<List<MuscleGroup>> getMuscleGroups() =>
      _guard('load body parts', () async {
        final models = await datasource.getBodyParts();
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<List<Equipment>> getEquipment() => _guard('load equipment', () async {
    final models = await datasource.getEquipment();
    return models.map((m) => m.toEntity()).toList();
  });

  Future<T> _guard<T>(String action, Future<T> Function() run) async {
    try {
      return await run();
    } on ApiException catch (e) {
      _logger.error('ExerciseRepository: failed to $action', error: e.message);
      throw ApiException.mapApiException(e);
    } catch (e) {
      _logger.error('ExerciseRepository: unexpected error ($action)', error: e);
      rethrow;
    }
  }
}

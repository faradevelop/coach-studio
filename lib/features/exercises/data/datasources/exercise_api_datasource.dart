import 'package:coach_studio/core/logger/app_logger.dart';
import 'package:coach_studio/core/network/api_client.dart';
import 'package:coach_studio/core/network/api_exception.dart';
import 'package:coach_studio/features/exercises/data/models/equipment_model.dart';
import 'package:coach_studio/features/exercises/data/models/exercise_model.dart';
import 'package:coach_studio/features/exercises/data/models/exercise_update_model.dart';
import 'package:coach_studio/features/exercises/data/models/muscle_group_model.dart';

class ExerciseApiDatasource {
  final ApiClient client;
  final AppLogger _logger;

  ExerciseApiDatasource({required this.client, required this._logger});

  /// Without `updatedSince` the Backend returns only ACTIVE exercises; with
  /// it, everything changed since then, deactivated ones included. A very
  /// old date therefore means "all exercises".
  static const String _allExercisesSince = '2000-01-01';

  /// `GET /exercises`. Always Persian (`locale=fa`, English as fallback).
  Future<List<ExerciseModel>> searchExercises({
    String? search,
    String? difficulty,
    String? equipmentSlug,
    String? goal,
    List<String>? muscleSlugs,
    bool includeInactive = false,
  }) async {
    final query = <String, String>{'locale': 'fa'};
    if (search != null && search.trim().isNotEmpty) {
      final term = search.trim();
      query['search'] = term.length > 100 ? term.substring(0, 100) : term;
    }
    if (difficulty != null && difficulty.isNotEmpty) {
      query['difficulty'] = difficulty;
    }
    if (equipmentSlug != null && equipmentSlug.isNotEmpty) {
      query['equipment'] = equipmentSlug;
    }
    if (goal != null && goal.isNotEmpty) query['goal'] = goal;
    if (muscleSlugs != null && muscleSlugs.isNotEmpty) {
      query['muscles'] = muscleSlugs.join(',');
    }
    if (includeInactive) query['updatedSince'] = _allExercisesSince;

    final qs = query.entries
        .map(
          (e) =>
              '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}',
        )
        .join('&');

    final data = await client.get('/exercises?$qs') as List<dynamic>;
    final exercises = data
        .map((json) => ExerciseModel.fromJson(json as Map<String, dynamic>))
        .toList();
    _logger.debug(
      'ExerciseDataSource: search returned ${exercises.length} exercises',
    );
    return exercises;
  }

  Future<ExerciseModel?> getExerciseById(String id) async {
    try {
      final data =
          await client.get('/exercises/$id?locale=fa') as Map<String, dynamic>;
      return ExerciseModel.fromJson(data);
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<void> updateExercise(String id, ExerciseUpdateModel update) async {
    await client.put('/exercises/$id', update.toRequestJson());
  }

  /// Body parts with their muscles, in display order.
  Future<List<MuscleGroupModel>> getBodyParts() async {
    final data = await client.get('/body-parts') as List<dynamic>;
    final groups = data
        .map((json) => MuscleGroupModel.fromJson(json as Map<String, dynamic>))
        .toList();
    _logger.debug('ExerciseDataSource: loaded ${groups.length} body parts');
    return groups;
  }

  Future<List<EquipmentModel>> getEquipment() async {
    final data = await client.get('/equipment') as List<dynamic>;
    return data
        .map((json) => EquipmentModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}

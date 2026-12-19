import 'package:coach_studio/core/error/app_exception.dart';
import 'package:coach_studio/core/logger/app_logger.dart';
import 'package:coach_studio/features/exercises/domain/entities/equipment.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_filter.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_update.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';
import 'package:coach_studio/features/exercises/domain/repositories/exercise_repository.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExerciseCubit extends Cubit<ExerciseState> {
  static const _unexpectedMessage =
      'خطای غیرمنتظره‌ای رخ داد. دوباره تلاش کنید.';

  final ExerciseRepository repository;
  final AppLogger _logger;

  /// Admin list: also shows deactivated exercises (so they can be re-enabled).
  final bool includeInactive;

  List<MuscleGroup> _muscleGroups = [];
  List<Equipment> _equipment = [];
  bool _metaLoaded = false;
  Future<bool>? _metaFuture;
  ExerciseFilter _filter = const ExerciseFilter();
  int _requestId = 0;

  /// Size of the UNFILTERED catalog returned by the list query, or null if
  /// not loaded yet.
  int? _totalExercises;

  /// Body parts with their muscles, in display order.
  List<MuscleGroup> get muscleGroups => _muscleGroups;
  List<Equipment> get equipment => _equipment;
  bool get isMetaLoaded => _metaLoaded;
  ExerciseFilter get filter => _filter;
  int? get totalExercises => _totalExercises;

  ExerciseCubit({
    required this.repository,
    required this._logger,
    this.includeInactive = false,
  }) : super(ExerciseInitial()) {
    ensureMetaLoaded();
  }

  /// Loads stable metadata (body parts + equipment). Retryable; never throws.
  Future<bool> ensureMetaLoaded() {
    if (_metaLoaded) return Future.value(true);
    return _metaFuture ??= _loadMeta();
  }

  Future<bool> _loadMeta() async {
    try {
      final (groups, equipment) = await (
        repository.getMuscleGroups(),
        repository.getEquipment(),
      ).wait;
      _muscleGroups = groups;
      _equipment = equipment;
      _metaLoaded = true;
      return true;
    } catch (e) {
      _logger.error(
        'ExerciseCubit: failed to load exercise metadata',
        error: e,
      );
      return false;
    } finally {
      _metaFuture = null;
    }
  }

  Future<List<Exercise>> _search(
    ExerciseFilter f, {
    required bool withInactive,
  }) => repository.searchExercises(
    search: f.search,
    difficulty: f.difficulty?.name,
    equipmentSlug: f.equipment?.slug,
    goal: f.goal?.name,
    muscleSlugs: f.muscles.map((m) => m.slug).toList(),
    includeInactive: withInactive,
  );

  Future<void> loadExercises() => _load(showLoading: true);

  /// Server-side search/filter for the shared list state (list page).
  Future<void> applyFilter(ExerciseFilter filter) {
    _filter = filter;
    return _load(showLoading: false); // keeps the search field mounted
  }

  /// Stateless query (wizard): active exercises only; does not touch the
  /// list state or [filter].
  Future<List<Exercise>> searchExercises(ExerciseFilter filter) =>
      _search(filter, withInactive: false);

  void _syncTotal(List<Exercise> exercises) {
    if (_filter.isEmpty) _totalExercises = exercises.length;
  }

  Future<void> _load({required bool showLoading}) async {
    _logger.debug('ExerciseCubit: loading exercises');
    final requestId = ++_requestId;
    if (showLoading) emit(ExerciseLoading());
    try {
      final exercises = await _search(_filter, withInactive: includeInactive);
      if (requestId != _requestId) return; // stale response
      _syncTotal(exercises);
      emit(ExerciseLoaded(exercises: exercises));
    } on AppException catch (e) {
      if (requestId != _requestId) return;
      _logger.error(
        'ExerciseCubit: failed to load exercises',
        error: e.message,
      );
      emit(ExerciseError(e.message));
    } catch (e) {
      if (requestId != _requestId) return;
      _logger.error(
        'ExerciseCubit: unexpected error loading exercises',
        error: e,
      );
      emit(ExerciseError(_unexpectedMessage));
    }
  }

  /// Throws on failure.
  Future<void> _refreshExercises() async {
    final requestId = ++_requestId;
    final exercises = await _search(_filter, withInactive: includeInactive);
    if (requestId != _requestId) return;
    _syncTotal(exercises);
    emit(ExerciseLoaded(exercises: exercises));
  }

  /// Admin: change only `isActive` / Persian name / Persian tips.
  Future<bool> updateExercise(String id, ExerciseUpdate update) => _mutate(
    action: 'update exercise $id',
    run: () => repository.updateExercise(id, update),
  );

  /// A failed mutation restores the existing list instead of switching the
  /// page to Error. A failed refresh after a successful mutation is logged.
  Future<bool> _mutate({
    required String action,
    required Future<void> Function() run,
  }) async {
    final current = state;

    if (current is! ExerciseLoaded || current.isSubmitting) {
      _logger.warning(
        'ExerciseCubit: cannot $action — not loaded or already submitting',
      );
      return false;
    }

    emit(current.copyWith(isSubmitting: true));

    try {
      await run();
    } on AppException catch (e) {
      _logger.error('ExerciseCubit: failed to $action', error: e.message);
      _endSubmitting();
      return false;
    } catch (e) {
      _logger.error('ExerciseCubit: unexpected error ($action)', error: e);
      _endSubmitting();
      return false;
    }

    try {
      await _refreshExercises();
    } catch (e) {
      _logger.error('ExerciseCubit: refresh failed after $action', error: e);
    }

    _endSubmitting(); // no-op unless the refresh failed or was superseded
    return true;
  }

  void _endSubmitting() {
    final s = state;
    if (s is ExerciseLoaded && s.isSubmitting) {
      emit(s.copyWith(isSubmitting: false));
    }
  }
}

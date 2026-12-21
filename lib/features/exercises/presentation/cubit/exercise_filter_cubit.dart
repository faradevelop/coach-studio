import 'package:coach_studio/features/exercises/domain/entities/equipment.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_filter.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';
import 'package:coach_studio/features/exercises/domain/enums/difficulty.dart';
import 'package:coach_studio/features/exercises/domain/enums/exercise_goal.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the currently APPLIED [ExerciseFilter]. In-progress selections of a
/// filter panel live in that panel's own state and reach this Cubit only
/// through the apply* methods.
///
/// [initial] lets the list page start from the filter already applied on the
/// app-wide ExerciseCubit.
class ExerciseFilterCubit extends Cubit<ExerciseFilter> {
  ExerciseFilterCubit([super.initial = const ExerciseFilter()]);

  void applySearch(String search) {
    final s = search.trim();
    if (s == state.search) return;
    emit(state.copyWith(search: s));
  }

  void applyMuscles(List<Muscle> muscles) =>
      emit(state.copyWith(muscles: muscles));

  void applyEquipment(Equipment? e) =>
      emit(state.copyWith(equipment: e, clearEquipment: e == null));

  void applyDifficulty(Difficulty? d) =>
      emit(state.copyWith(difficulty: d, clearDifficulty: d == null));

  void applyGoal(ExerciseGoal? g) =>
      emit(state.copyWith(goal: g, clearGoal: g == null));

  void clearMuscles() => emit(state.copyWith(muscles: const []));
  void clearEquipment() => emit(state.copyWith(clearEquipment: true));
  void clearDifficulty() => emit(state.copyWith(clearDifficulty: true));
  void clearGoal() => emit(state.copyWith(clearGoal: true));
  void clearAll() => emit(ExerciseFilter(search: state.search));
}

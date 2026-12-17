// lib/features/workout_programs/presentation/cubit/program_exercise_wizard_state.dart
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/training_system.dart';

/// The wizard's 3 steps live ONLY here (inside one bottom sheet).
enum WizardStep { day, selectExercises, configure }

class ExerciseItemConfig {
  final List<String> reps;
  final String tempo;
  final String description;

  const ExerciseItemConfig({
    this.reps = const [],
    this.tempo = '-',
    this.description = '',
  });

  ExerciseItemConfig copyWith({
    List<String>? reps,
    String? tempo,
    String? description,
  }) {
    return ExerciseItemConfig(
      reps: reps ?? this.reps,
      tempo: tempo ?? this.tempo,
      description: description ?? this.description,
    );
  }
}

class ProgramExerciseWizardState {
  final WizardStep step;
  final int day;
  final TrainingSystem trainingSystem;
  final List<Exercise> selectedExercises;
  final Map<String, ExerciseItemConfig> itemConfigs; // keyed by exerciseId
  final String sets;
  final String rest;
  final bool isSubmitting;
  final String? errorMessage;

  const ProgramExerciseWizardState({
    this.step = WizardStep.day,
    this.day = 1,
    this.trainingSystem = TrainingSystem.normal,
    this.selectedExercises = const [],
    this.itemConfigs = const {},
    this.sets = '3',
    this.rest = '30',
    this.isSubmitting = false,
    this.errorMessage,
  });

  /// How many exercises the chosen system takes. Exhaustive on purpose: a new
  /// [TrainingSystem] must state its size here.
  int get maxSelection => switch (trainingSystem) {
    TrainingSystem.normal => 1,
    TrainingSystem.superSet => 2,
  };

  bool get canProceedToConfigure => selectedExercises.length == maxSelection;

  ProgramExerciseWizardState copyWith({
    WizardStep? step,
    int? day,
    TrainingSystem? trainingSystem,
    List<Exercise>? selectedExercises,
    Map<String, ExerciseItemConfig>? itemConfigs,
    String? sets,
    String? rest,
    bool? isSubmitting,
  }) {
    return ProgramExerciseWizardState(
      step: step ?? this.step,
      day: day ?? this.day,
      trainingSystem: trainingSystem ?? this.trainingSystem,
      selectedExercises: selectedExercises ?? this.selectedExercises,
      itemConfigs: itemConfigs ?? this.itemConfigs,
      sets: sets ?? this.sets,
      rest: rest ?? this.rest,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

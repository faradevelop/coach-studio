import 'package:coach_studio/features/exercises/domain/entities/equipment.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_translation.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';
import 'package:coach_studio/features/exercises/domain/enums/body_part.dart';
import 'package:coach_studio/features/exercises/domain/enums/difficulty.dart';
import 'package:coach_studio/features/exercises/domain/enums/exercise_category.dart';
import 'package:coach_studio/features/exercises/domain/enums/exercise_goal.dart';
import 'package:coach_studio/features/exercises/domain/enums/force_type.dart';
import 'package:coach_studio/features/exercises/domain/enums/mechanic.dart';

class Exercise {
  final String id;

  /// Name in [locale] (Persian by default, English fallback).
  final String name;
  final List<String> tips;
  final String? locale;

  /// Null source = manual exercise; otherwise it comes from the dataset.
  final String? source;
  final String? externalId;

  final ExerciseCategory? category;
  final Mechanic? mechanic;
  final ForceType? forceType;
  final Difficulty difficulty;
  final BodyPart? bodyPart;
  final Equipment? equipment;
  final bool isUnilateral;
  final double? met;
  final List<ExerciseGoal> goals;
  final List<Muscle> primaryMuscles;
  final List<Muscle> secondaryMuscles;

  final bool isActive;

  /// Admin only.
  final String? inactiveReason;
  final List<ExerciseTranslation>? translations;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Exercise({
    required this.id,
    required this.name,
    required this.difficulty,
    required this.isActive,
    this.tips = const [],
    this.locale,
    this.source,
    this.externalId,
    this.category,
    this.mechanic,
    this.forceType,
    this.bodyPart,
    this.equipment,
    this.isUnilateral = false,
    this.met,
    this.goals = const [],
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
    this.inactiveReason,
    this.translations,
    this.createdAt,
    this.updatedAt,
  });

  bool get isFromDataset => source != null;

  ExerciseTranslation? translationFor(String locale) {
    final list = translations;
    if (list == null) return null;
    for (final t in list) {
      if (t.locale == locale) return t;
    }
    return null;
  }
}

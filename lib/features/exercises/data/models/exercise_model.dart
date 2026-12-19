import 'package:coach_studio/core/utils/enum_parser.dart';
import 'package:coach_studio/features/exercises/data/models/equipment_model.dart';
import 'package:coach_studio/features/exercises/data/models/exercise_translation_model.dart';
import 'package:coach_studio/features/exercises/data/models/muscle_model.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:coach_studio/features/exercises/domain/enums/body_part.dart';
import 'package:coach_studio/features/exercises/domain/enums/difficulty.dart';
import 'package:coach_studio/features/exercises/domain/enums/exercise_category.dart';
import 'package:coach_studio/features/exercises/domain/enums/exercise_goal.dart';
import 'package:coach_studio/features/exercises/domain/enums/force_type.dart';
import 'package:coach_studio/features/exercises/domain/enums/mechanic.dart';

/// Maps `ExerciseResource`. Unknown enum values become null (never throw).
class ExerciseModel {
  final String id;
  final String name;
  final List<String> tips;
  final String? locale;
  final String? source;
  final String? externalId;
  final ExerciseCategory? category;
  final Mechanic? mechanic;
  final ForceType? forceType;
  final Difficulty difficulty;
  final BodyPart? bodyPart;
  final EquipmentModel? equipment;
  final bool isUnilateral;
  final double? met;
  final List<ExerciseGoal> goals;
  final List<MuscleModel> primaryMuscles;
  final List<MuscleModel> secondaryMuscles;
  final bool isActive;
  final String? inactiveReason;
  final List<ExerciseTranslationModel>? translations;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ExerciseModel({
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

  static List<MuscleModel> _muscles(Object? raw) =>
      (raw as List<dynamic>? ?? [])
          .map((m) => MuscleModel.fromJson(m as Map<String, dynamic>))
          .toList();

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    final equipment = json['equipment'];
    final translations = json['translations'];

    return ExerciseModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      tips: (json['tips'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      locale: json['locale'] as String?,
      source: json['source'] as String?,
      externalId: json['externalId'] as String?,
      category: tryEnumByName(ExerciseCategory.values, json['category']),
      mechanic: tryEnumByName(Mechanic.values, json['mechanic']),
      forceType: ForceType.fromSlug(json['forceType']),
      difficulty:
          tryEnumByName(Difficulty.values, json['difficulty']) ??
          Difficulty.intermediate,
      bodyPart: BodyPart.fromSlug(json['bodyPart']),
      equipment: equipment is Map<String, dynamic>
          ? EquipmentModel.fromJson(equipment)
          : null,
      isUnilateral: json['isUnilateral'] as bool? ?? false,
      met: (json['met'] as num?)?.toDouble(),
      goals: (json['goals'] as List<dynamic>? ?? [])
          .map((g) => tryEnumByName(ExerciseGoal.values, g))
          .whereType<ExerciseGoal>()
          .toList(),
      primaryMuscles: _muscles(json['primaryMuscles']),
      secondaryMuscles: _muscles(json['secondaryMuscles']),
      isActive: json['isActive'] as bool? ?? true,
      inactiveReason: json['inactiveReason'] as String?,
      translations: translations is List<dynamic>
          ? translations
                .map(
                  (t) => ExerciseTranslationModel.fromJson(
                    t as Map<String, dynamic>,
                  ),
                )
                .toList()
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Exercise toEntity() => Exercise(
    id: id,
    name: name,
    tips: tips,
    locale: locale,
    source: source,
    externalId: externalId,
    category: category,
    mechanic: mechanic,
    forceType: forceType,
    difficulty: difficulty,
    bodyPart: bodyPart,
    equipment: equipment?.toEntity(),
    isUnilateral: isUnilateral,
    met: met,
    goals: goals,
    primaryMuscles: primaryMuscles.map((m) => m.toEntity()).toList(),
    secondaryMuscles: secondaryMuscles.map((m) => m.toEntity()).toList(),
    isActive: isActive,
    inactiveReason: inactiveReason,
    translations: translations?.map((t) => t.toEntity()).toList(),
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

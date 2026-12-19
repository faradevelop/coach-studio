import 'package:coach_studio/features/exercises/domain/entities/exercise_translation.dart';

class ExerciseTranslationModel {
  final String locale;
  final String name;
  final List<String> tips;
  final String origin;

  const ExerciseTranslationModel({
    required this.locale,
    required this.name,
    required this.tips,
    required this.origin,
  });

  factory ExerciseTranslationModel.fromJson(Map<String, dynamic> json) {
    return ExerciseTranslationModel(
      locale: json['locale'] as String,
      name: json['name'] as String,
      tips: (json['tips'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      origin: json['origin'] as String? ?? '',
    );
  }

  ExerciseTranslation toEntity() => ExerciseTranslation(
    locale: locale,
    name: name,
    tips: tips,
    origin: origin,
  );
}

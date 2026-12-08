import 'package:coach_studio/features/exercises/data/models/muscle_model.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';

/// Maps one item of `GET /muscle-groups` (muscles nested, already ordered).
class MuscleGroupModel {
  final String id;
  final String name;
  final String slug;
  final List<MuscleModel> muscles;

  const MuscleGroupModel({
    required this.id,
    required this.name,
    required this.slug,
    this.muscles = const [],
  });

  factory MuscleGroupModel.fromJson(Map<String, dynamic> json) {
    return MuscleGroupModel(
      id: json['id'].toString(),
      name: json['name'] as String,
      slug: json['slug'] as String,
      muscles: (json['muscles'] as List<dynamic>? ?? [])
          .map((m) => MuscleModel.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }

  MuscleGroup toEntity() => MuscleGroup(
    id: id,
    name: name,
    slug: slug,
    muscles: muscles.map((m) => m.toEntity()).toList(),
  );
}

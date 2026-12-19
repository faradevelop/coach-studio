import 'package:coach_studio/features/exercises/data/models/muscle_model.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';

/// One item of `GET /body-parts`.
class MuscleGroupModel {
  final String slug;
  final String name;
  final String? nameFa;
  final int sortOrder;
  final List<MuscleModel> muscles;

  const MuscleGroupModel({
    required this.slug,
    required this.name,
    this.nameFa,
    this.sortOrder = 0,
    this.muscles = const [],
  });

  factory MuscleGroupModel.fromJson(Map<String, dynamic> json) {
    return MuscleGroupModel(
      slug: json['slug'] as String,
      name: json['name'] as String,
      nameFa: json['nameFa'] as String?,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      muscles: (json['muscles'] as List<dynamic>? ?? [])
          .map((m) => MuscleModel.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }

  MuscleGroup toEntity() => MuscleGroup(
    slug: slug,
    name: name,
    nameFa: nameFa,
    sortOrder: sortOrder,
    muscles: muscles.map((m) => m.toEntity()).toList(),
  );
}

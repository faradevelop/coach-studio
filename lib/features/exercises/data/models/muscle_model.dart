import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';

class MuscleModel {
  final String id;
  final String name;
  final String? nameFa;
  final String slug;
  final String region;

  const MuscleModel({
    required this.id,
    required this.name,
    required this.slug,
    this.nameFa,
    this.region = '',
  });

  factory MuscleModel.fromJson(Map<String, dynamic> json) {
    return MuscleModel(
      id: json['id'].toString(),
      name: json['name'] as String,
      nameFa: json['nameFa'] as String?,
      slug: json['slug'] as String,
      region: json['region'] as String? ?? '',
    );
  }

  Muscle toEntity() =>
      Muscle(id: id, name: name, nameFa: nameFa, slug: slug, region: region);
}

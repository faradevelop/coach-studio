import 'package:coach_studio/features/exercises/domain/entities/equipment.dart';

class EquipmentModel {
  final String id;
  final String slug;
  final String name;
  final String? nameFa;

  const EquipmentModel({
    required this.id,
    required this.slug,
    required this.name,
    this.nameFa,
  });

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    return EquipmentModel(
      id: json['id'].toString(),
      slug: json['slug'] as String,
      name: json['name'] as String,
      nameFa: json['nameFa'] as String?,
    );
  }

  Equipment toEntity() =>
      Equipment(id: id, slug: slug, name: name, nameFa: nameFa);
}

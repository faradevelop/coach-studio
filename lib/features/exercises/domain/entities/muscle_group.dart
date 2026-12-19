import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';

/// A body part with its muscles (`GET /body-parts`), already in display order.
class MuscleGroup {
  final String slug;
  final String name;
  final String? nameFa;
  final int sortOrder;
  final List<Muscle> muscles;

  const MuscleGroup({
    required this.slug,
    required this.name,
    this.nameFa,
    this.sortOrder = 0,
    this.muscles = const [],
  });

  String get displayName {
    final fa = nameFa?.trim();
    return (fa == null || fa.isEmpty) ? name : fa;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is MuscleGroup && other.slug == slug);

  @override
  int get hashCode => slug.hashCode;

  @override
  String toString() => 'MuscleGroup($slug)';
}

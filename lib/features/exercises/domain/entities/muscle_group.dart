import 'package:coach_studio/features/exercises/domain/entities/muscle.dart';

/// A group of muscles from the Backend's catalog (`GET /muscle-groups`).
/// Groups are reference data: the apps only read them.
class MuscleGroup {
  final String id;
  final String name;
  final String slug;
  final List<Muscle> muscles;

  const MuscleGroup({
    required this.id,
    required this.name,
    required this.slug,
    this.muscles = const [],
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is MuscleGroup && other.id == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'MuscleGroup($slug)';
}

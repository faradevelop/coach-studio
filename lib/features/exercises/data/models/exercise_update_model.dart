import 'package:coach_studio/features/exercises/domain/entities/exercise_update.dart';

/// Body of `PUT /exercises/{id}` for a dataset exercise. The Backend rejects
/// any other key with 422, so only these three are ever sent.
class ExerciseUpdateModel {
  final bool isActive;
  final String? nameFa;
  final List<String> tipsFa;

  const ExerciseUpdateModel({
    required this.isActive,
    required this.nameFa,
    required this.tipsFa,
  });

  factory ExerciseUpdateModel.fromEntity(ExerciseUpdate e) {
    final name = e.nameFa?.trim();
    return ExerciseUpdateModel(
      isActive: e.isActive,
      nameFa: (name == null || name.isEmpty) ? null : name,
      tipsFa: [
        for (final t in e.tipsFa)
          if (t.trim().isNotEmpty) t.trim(),
      ],
    );
  }

  Map<String, dynamic> toRequestJson() => {
    'isActive': isActive,
    'nameFa': nameFa,
    'tipsFa': tipsFa,
  };
}

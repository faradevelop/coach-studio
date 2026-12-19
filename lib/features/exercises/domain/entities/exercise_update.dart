/// The only fields an admin may change on a dataset exercise.
class ExerciseUpdate {
  final bool isActive;

  /// Null / blank removes the Persian translation.
  final String? nameFa;
  final List<String> tipsFa;

  const ExerciseUpdate({
    required this.isActive,
    this.nameFa,
    this.tipsFa = const [],
  });
}

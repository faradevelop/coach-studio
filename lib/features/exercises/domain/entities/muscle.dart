/// A target muscle from the Backend catalog (`/muscles`, `/body-parts`).
class Muscle {
  final String id;
  final String name;
  final String? nameFa;
  final String slug;

  /// Body-part slug this muscle belongs to (e.g. `upper_arms`).
  final String region;

  const Muscle({
    required this.id,
    required this.name,
    required this.slug,
    this.nameFa,
    this.region = '',
  });

  String get displayName {
    final fa = nameFa?.trim();
    return (fa == null || fa.isEmpty) ? name : fa;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Muscle && other.id == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Muscle($slug)';
}

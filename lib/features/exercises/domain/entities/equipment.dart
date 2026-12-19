class Equipment {
  final String id;
  final String slug;
  final String name;
  final String? nameFa;

  const Equipment({
    required this.id,
    required this.slug,
    required this.name,
    this.nameFa,
  });

  String get displayName {
    final fa = nameFa?.trim();
    return (fa == null || fa.isEmpty) ? name : fa;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Equipment && other.id == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Equipment($slug)';
}

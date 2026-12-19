enum ForceType {
  dynamicForce('dynamic', 'پویا'),
  pull('pull', 'کشیدنی'),
  push('push', 'فشاری'),
  staticForce('static', 'ایستا');

  final String slug;
  final String label;

  const ForceType(this.slug, this.label);

  /// Unknown / non-string values return null (never throws).
  static ForceType? fromSlug(Object? value) {
    if (value is! String) return null;
    for (final v in values) {
      if (v.slug == value) return v;
    }
    return null;
  }
}

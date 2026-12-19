enum BodyPart {
  chest('chest', 'سینه'),
  back('back', 'پشت'),
  shoulders('shoulders', 'سرشانه'),
  upperArms('upper_arms', 'بازو'),
  lowerArms('lower_arms', 'ساعد'),
  core('core', 'میان‌تنه'),
  upperLegs('upper_legs', 'ران'),
  lowerLegs('lower_legs', 'ساق پا'),
  fullBody('full_body', 'تمام بدن');

  final String slug;
  final String label;

  const BodyPart(this.slug, this.label);

  static BodyPart? fromSlug(Object? value) {
    if (value is! String) return null;
    for (final v in values) {
      if (v.slug == value) return v;
    }
    return null;
  }
}

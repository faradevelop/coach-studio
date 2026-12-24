class AthleteInfo {
  /// Shown in the PDF in place of a value that was not provided.
  static const String blank = '-';

  final String fullName;
  final String height;
  final String weight;
  final DateTime date;

  const AthleteInfo({
    required this.fullName,
    required this.height,
    required this.weight,
    required this.date,
  });

  /// Every value is optional; a missing one becomes [blank].
  factory AthleteInfo.fromValues({
    String? fullName,
    int? height,
    double? weight,
    required DateTime date,
  }) {
    final name = fullName?.trim() ?? '';
    return AthleteInfo(
      fullName: name.isEmpty ? blank : name,
      height: height?.toString() ?? blank,
      weight: weight == null
          ? blank
          : (weight == weight.roundToDouble()
                ? weight.toInt().toString()
                : weight.toString()),
      date: date,
    );
  }
}

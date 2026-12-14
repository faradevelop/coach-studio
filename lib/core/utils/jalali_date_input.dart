import 'package:coach_studio/core/localization/formatters/app_number_formatter.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

/// Parsing / validation of a Jalali date typed by hand as `سال/ماه/روز`
/// (e.g. `1378/05/14`). Accepts Persian, Arabic and Latin digits.
abstract final class JalaliDateInput {
  JalaliDateInput._();

  static const int minYear = 1300;

  static final RegExp _pattern = RegExp(r'^(\d{4})/(\d{1,2})/(\d{1,2})$');

  static const String formatError =
      'تاریخ را به‌ ترتیب سال، ماه، روز وارد کنید';
  static const String rangeError = 'تاریخ تولد معتبر نیست';

  /// Returns the date, or null when [raw] is not a real calendar date
  /// inside [minYear]..current year.
  static Jalali? tryParse(String? raw) {
    final text = AppNumberFormatter.toEnglish(
      raw,
    ).replaceAll(RegExp(r'\s'), '').replaceAll('-', '/');
    final match = _pattern.firstMatch(text);
    if (match == null) return null;

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);

    if (year < minYear || year > Jalali.now().year) return null;
    if (month < 1 || month > 12) return null;
    if (day < 1 || day > Jalali(year, month, 1).monthLength) return null;

    return Jalali(year, month, day);
  }

  static DateTime? tryParseToDateTime(String? raw) =>
      tryParse(raw)?.toDateTime();

  /// Form validator: empty is allowed (the field is optional).
  static String? validate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final date = tryParse(raw);
    if (date == null) return formatError;
    if (date.toDateTime().isAfter(DateTime.now())) return rangeError;
    return null;
  }

  /// `yyyy/mm/dd` in Latin digits.
  static String format(DateTime date) {
    final j = Jalali.fromDateTime(date);
    return '${j.year.toString().padLeft(4, '0')}/'
        '${j.month.toString().padLeft(2, '0')}/'
        '${j.day.toString().padLeft(2, '0')}';
  }
}

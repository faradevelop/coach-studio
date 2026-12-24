import 'package:persian_datetime_picker/persian_datetime_picker.dart';

/// `title_1405-10-02.pdf` (Jalali date, Latin digits).
abstract final class PdfFileNameBuilder {
  PdfFileNameBuilder._();

  static const int _maxTitleLength = 80;
  static final RegExp _forbidden = RegExp(r'[\\/:*?"<>|\x00-\x1F]');

  static String build(String title, DateTime date) {
    var safe = title.replaceAll(_forbidden, '-').trim();
    safe = String.fromCharCodes(safe.runes.take(_maxTitleLength)).trim();
    if (safe.isEmpty) safe = 'program';

    final j = Jalali.fromDateTime(date);
    final month = j.month.toString().padLeft(2, '0');
    final day = j.day.toString().padLeft(2, '0');
    return '${safe}_${j.year}-$month-$day.pdf';
  }
}

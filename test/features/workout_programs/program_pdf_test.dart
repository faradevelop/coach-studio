import 'package:coach_studio/features/workout_programs/domain/entities/athlete_info.dart';
import 'package:coach_studio/features/workout_programs/domain/services/pdf_file_name_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final date = DateTime(2026, 12, 23); // 1405-10-02

  test('file name has the title and the Jalali date', () {
    expect(PdfFileNameBuilder.build('حجم', date), 'حجم_1405-10-02.pdf');
  });

  test('forbidden characters and empty titles are handled', () {
    expect(PdfFileNameBuilder.build('a/b:c', date), 'a-b-c_1405-10-02.pdf');
    expect(PdfFileNameBuilder.build('  ', date), 'program_1405-10-02.pdf');
  });

  test('missing athlete values become a dash', () {
    final info = AthleteInfo.fromValues(fullName: ' ', date: date);
    expect([info.fullName, info.height, info.weight], ['-', '-', '-']);
  });

  test('whole weights drop the decimal part', () {
    expect(AthleteInfo.fromValues(weight: 70, date: date).weight, '70');
    expect(AthleteInfo.fromValues(weight: 72.5, date: date).weight, '72.5');
  });
}

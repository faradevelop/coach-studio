import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:coach_studio/features/exercises/domain/enums/difficulty.dart';
import 'package:coach_studio/features/workout_programs/data/services/workout_program_pdf_generator.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/athlete_info.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/program_exercise.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/program_exercise_details.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/program_exercise_item.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program_details.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/program_goal.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/program_level.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/training_system.dart';
import 'package:coach_studio/features/workout_programs/domain/services/pdf_file_name_builder.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/src/pdf/font/ttf_parser.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  test('PDF fonts render ZWNJ without a visible glyph', () async {
    for (final fontAsset in [
      'assets/fonts/pdf/Estedad_Regular.ttf',
      'assets/fonts/pdf/Estedad_Bold.ttf',
    ]) {
      final font = TtfParser(await rootBundle.load(fontAsset));
      final zwnjGlyph = font.charToGlyphIndexMap[0x200C];
      expect(zwnjGlyph, isNotNull);
      final zwnjGlyphIndex = zwnjGlyph!;

      final metrics = font.glyphInfoMap[zwnjGlyphIndex]!;
      expect(metrics.advanceWidth, 0);
      expect(metrics.width, 0);
      expect(metrics.height, 0);
      expect(font.readGlyph(zwnjGlyphIndex).data, isEmpty);

      for (final codePoint in [
        0x067E, // Persian peh
        0x06CC, // Persian yeh
        0xFB58, // initial peh form
        0xFBFC, // final yeh form
        0x0042, // Latin B for mixed-script content
        0x0032, // digit 2
        0x002C, // comma
      ]) {
        expect(font.charToGlyphIndexMap, contains(codePoint));
      }
    }
  });

  test('PDF generation supports Persian ZWNJ and mixed-script text', () async {
    const exerciseNames = [
      'عضله‌سازی',
      'برنامه‌ریزی',
      'وزنه‌برداری',
      'می‌تواند',
      'پرس سینه هالتر - Bench Press 3×10, (A/B)',
      'نگه‌داشتن وضعیت ۹۰/۹۰',
    ];

    final exercises = [
      for (var index = 0; index < exerciseNames.length; index++)
        _exerciseDetails(index, exerciseNames[index]),
    ];
    final details = WorkoutProgramDetails(
      program: WorkoutProgram(
        id: 'pdf-test',
        title: 'برنامه‌ریزی عضله‌سازی',
        goal: ProgramGoal.hypertrophy,
        level: ProgramLevel.beginner,
        daysPerWeek: 3,
        notes: 'می‌تواند: strength 3×10, (هفته ۲)؛ وزنه‌برداری',
        isTemplate: false,
      ),
      exercises: exercises,
    );

    final bytes = await WorkoutProgramPdfGenerator().generate(
      details: details,
      athlete: AthleteInfo(
        fullName: 'آزمایشی',
        height: '175',
        weight: '70',
        date: date,
      ),
    );

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(String.fromCharCodes(bytes), contains('Estedad'));
  });
}

ProgramExerciseDetails _exerciseDetails(int order, String name) {
  final item = ProgramExerciseItem(
    id: 'item-$order',
    programExerciseId: 'program-exercise-$order',
    exerciseId: 'exercise-$order',
    order: order,
    reps: const ['10'],
    tempo: '3-1-2',
  );

  return ProgramExerciseDetails(
    programExercise: ProgramExercise(
      id: 'program-exercise-$order',
      workoutId: 'pdf-test',
      day: 1,
      order: order,
      sets: '3',
      rest: '90',
      trainingSystem: TrainingSystem.normal,
      items: [item],
    ),
    items: [
      ProgramExerciseItemDetails(
        item: item,
        exercise: Exercise(
          id: 'exercise-$order',
          name: name,
          difficulty: Difficulty.beginner,
          isActive: true,
        ),
      ),
    ],
  );
}

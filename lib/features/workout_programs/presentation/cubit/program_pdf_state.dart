import 'package:coach_studio/features/workout_programs/domain/entities/generated_pdf.dart';

sealed class ProgramPdfState {
  const ProgramPdfState();
}

class ProgramPdfIdle extends ProgramPdfState {
  const ProgramPdfIdle();
}

/// Fetching the athlete or building the document.
class ProgramPdfGenerating extends ProgramPdfState {
  const ProgramPdfGenerating();
}

class ProgramPdfReady extends ProgramPdfState {
  final GeneratedPdf file;

  const ProgramPdfReady(this.file);
}

class ProgramPdfFailure extends ProgramPdfState {
  final String message;

  const ProgramPdfFailure(this.message);
}

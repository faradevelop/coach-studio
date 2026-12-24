import 'package:coach_studio/core/error/app_exception.dart';
import 'package:coach_studio/core/logger/app_logger.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:coach_studio/features/athlete/domain/repositories/athlete_repository.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/athlete_info.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/generated_pdf.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program_details.dart';
import 'package:coach_studio/features/workout_programs/domain/services/pdf_file_name_builder.dart';
import 'package:coach_studio/features/workout_programs/domain/services/pdf_file_sharing_service.dart';
import 'package:coach_studio/features/workout_programs/domain/services/workout_program_pdf_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'program_pdf_state.dart';

typedef PdfShareResult = ({PdfShareStatus status, bool textCopied});

typedef ManualShareResult = ({bool saved, bool textCopied, bool opened});

class ProgramPdfCubit extends Cubit<ProgramPdfState> {
  static const _athleteError = 'دریافت اطلاعات ورزشکار ناموفق بود.';
  static const _generateError = 'ساخت PDF با خطا مواجه شد';

  final WorkoutProgramPdfService _pdfService;
  final PdfFileSharingService _sharing;
  final AthleteRepository _athletes;
  final AppLogger _logger;

  ProgramPdfCubit({
    required this._pdfService,
    required this._sharing,
    required this._athletes,
    required this._logger,
  }) : super(const ProgramPdfIdle());

  void _safeEmit(ProgramPdfState state) {
    if (!isClosed) emit(state);
  }

  /// The athlete an assigned program belongs to, or null on failure
  /// (the state is then [ProgramPdfFailure]).
  Future<Athlete?> loadAthlete(String? athleteId) async {
    if (athleteId == null) {
      _safeEmit(const ProgramPdfFailure(_athleteError));
      return null;
    }
    _safeEmit(const ProgramPdfGenerating());
    try {
      final athlete = await _athletes.getAthlete(athleteId);
      _safeEmit(const ProgramPdfIdle());
      return athlete;
    } on AppException catch (e) {
      _safeEmit(ProgramPdfFailure(e.message));
    } catch (e, st) {
      _logger.error('Loading athlete for PDF failed', error: e, stackTrace: st);
      _safeEmit(const ProgramPdfFailure(_athleteError));
    }
    return null;
  }

  /// The single generation path of both program types.
  Future<GeneratedPdf?> generate(
    WorkoutProgramDetails details,
    AthleteInfo athlete,
  ) async {
    _safeEmit(const ProgramPdfGenerating());
    try {
      final bytes = await _pdfService.generate(
        details: details,
        athlete: athlete,
      );
      final title = details.program.title;
      final forAthlete = athlete.fullName == AthleteInfo.blank
          ? ''
          : ' برای ${athlete.fullName}';
      final file = GeneratedPdf(
        bytes: bytes,
        fileName: PdfFileNameBuilder.build(title, athlete.date),
        shareText: 'برنامه تمرینی «$title»$forAthlete',
      );
      _safeEmit(ProgramPdfReady(file));
      return file;
    } catch (e, st) {
      _logger.error('PDF generation failed', error: e, stackTrace: st);
      _safeEmit(const ProgramPdfFailure(_generateError));
      return null;
    }
  }

  Future<bool> save(GeneratedPdf file) => _sharing.save(file);

  // The two methods below are deliberately not `async`: every browser action
  // must start inside the same user tap.

  Future<PdfShareResult> share(GeneratedPdf file) {
    final copied = _sharing.copyText(file.shareText);
    final shared = _sharing.share(file);
    return Future.wait<Object>([
      shared,
      copied,
    ]).then((r) => (status: r[0] as PdfShareStatus, textCopied: r[1] as bool));
  }

  /// Fallback for browsers that cannot share files: download the PDF, copy
  /// the text and open the messenger; the user attaches the file.
  Future<ManualShareResult> shareManually(MessengerApp app, GeneratedPdf file) {
    final copied = _sharing.copyText(file.shareText);
    final saved = _sharing.save(file);
    final opened = _sharing.openMessenger(app, file.shareText);
    return Future.wait([
      saved,
      copied,
      opened,
    ]).then((r) => (saved: r[0], textCopied: r[1], opened: r[2]));
  }
}

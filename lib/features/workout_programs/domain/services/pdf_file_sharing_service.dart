import 'package:coach_studio/features/workout_programs/domain/entities/generated_pdf.dart';

enum PdfShareStatus { shared, dismissed, unsupported }

enum MessengerApp { telegram, whatsapp }

/// Every method must be called directly from a user tap: browsers block
/// sharing, clipboard access and new tabs otherwise.
abstract interface class PdfFileSharingService {
  /// Downloads the file (Web). Returns false on failure.
  Future<bool> save(GeneratedPdf file);

  /// Opens the system share sheet with the file only.
  Future<PdfShareStatus> share(GeneratedPdf file);

  Future<bool> copyText(String text);

  /// Opens the messenger with [text] prefilled (no file can be attached).
  Future<bool> openMessenger(MessengerApp app, String text);
}

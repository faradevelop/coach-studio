import 'package:coach_studio/core/logger/app_logger.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/generated_pdf.dart';
import 'package:coach_studio/features/workout_programs/domain/services/pdf_file_sharing_service.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class PlatformPdfSharingService implements PdfFileSharingService {
  final AppLogger _logger;

  PlatformPdfSharingService({required this._logger});

  @override
  Future<bool> save(GeneratedPdf file) => _guard(
    'save PDF',
    () => Printing.sharePdf(bytes: file.bytes, filename: file.fileName),
  );

  @override
  Future<PdfShareStatus> share(GeneratedPdf file) async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              file.bytes,
              mimeType: 'application/pdf',
              name: file.fileName,
            ),
          ],
          fileNameOverrides: [file.fileName],
          // No silent download: the UI offers the fallback explicitly.
          downloadFallbackEnabled: false,
        ),
      );
      return result.status == ShareResultStatus.dismissed
          ? PdfShareStatus.dismissed
          : PdfShareStatus.shared;
    } catch (e, st) {
      _logger.warning('PDF share unavailable', error: e, stackTrace: st);
      return PdfShareStatus.unsupported;
    }
  }

  @override
  Future<bool> copyText(String text) => _guard('copy share text', () async {
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  });

  @override
  Future<bool> openMessenger(MessengerApp app, String text) {
    final encoded = Uri.encodeComponent(text);
    final url = switch (app) {
      // Telegram requires `url`; there is no link to share, so the text
      // goes there.
      MessengerApp.telegram => 'https://t.me/share/url?url=$encoded',
      MessengerApp.whatsapp => 'https://wa.me/?text=$encoded',
    };
    return _guard(
      'open ${app.name}',
      () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    );
  }

  /// Calls [run] synchronously, so the user gesture is still active.
  Future<bool> _guard(String action, Future<bool> Function() run) async {
    try {
      return await run();
    } catch (e, st) {
      _logger.error('Failed to $action', error: e, stackTrace: st);
      return false;
    }
  }
}

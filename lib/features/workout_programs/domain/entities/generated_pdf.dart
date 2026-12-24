import 'dart:typed_data';

/// A PDF held in memory only; it is never uploaded or stored on a server.
class GeneratedPdf {
  final Uint8List bytes;
  final String fileName;

  /// Message that accompanies the file when it is shared.
  final String shareText;

  const GeneratedPdf({
    required this.bytes,
    required this.fileName,
    required this.shareText,
  });
}

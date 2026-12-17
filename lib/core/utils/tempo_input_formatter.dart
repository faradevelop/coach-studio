import 'package:flutter/services.dart';

class TempoInputFormatter extends TextInputFormatter {
  static const int _maxDigits = 3;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Extract only numeric characters.
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Limit input to three digits.
    final limitedLength = digits.length.clamp(0, _maxDigits).toInt();
    final limitedDigits = digits.substring(0, limitedLength);

    // Add separators between digits.
    final formattedText = limitedDigits.split('').join(' - ');

    // Preserve cursor position based on the number of digits
    // before the original cursor position.
    final cursorOffset = newValue.selection.extentOffset
        .clamp(0, newValue.text.length)
        .toInt();

    final digitsBeforeCursor = newValue.text
        .substring(0, cursorOffset)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length
        .clamp(0, limitedDigits.length)
        .toInt();

    final newCursorOffset = digitsBeforeCursor == 0
        ? 0
        : (digitsBeforeCursor * 4) - 3;

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: newCursorOffset),
      composing: TextRange.empty,
    );
  }
}

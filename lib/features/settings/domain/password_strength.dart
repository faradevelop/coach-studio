/// How strong a candidate password looks. Purely advisory: the only hard
/// rule enforced by the form is [PasswordStrengthEvaluator.minLength].
enum PasswordStrength {
  /// Nothing typed yet.
  empty,
  weak,
  medium,
  strong;

  /// Number of filled meter segments (0..3).
  int get level => index;
}

/// Pure, UI-free password strength rules.
///
///  * weak   — shorter than [minLength], or only ONE kind of character;
///  * medium — at least [minLength] characters and two kinds;
///  * strong — at least [strongLength] characters with ALL three kinds
///             (letters, digits, symbols).
///
/// "Kinds" are Unicode-aware, so Persian letters and digits count too.
abstract final class PasswordStrengthEvaluator {
  PasswordStrengthEvaluator._();

  static const int minLength = 8;
  static const int strongLength = 10;

  static final RegExp _letter = RegExp(r'\p{L}', unicode: true);
  static final RegExp _digit = RegExp(r'\p{N}', unicode: true);

  static PasswordStrength evaluate(String password) {
    if (password.isEmpty) return PasswordStrength.empty;

    final length = password.runes.length;
    final kinds = _kinds(password);

    if (length < minLength || kinds < 2) return PasswordStrength.weak;
    if (length >= strongLength && kinds == 3) return PasswordStrength.strong;
    return PasswordStrength.medium;
  }

  static int _kinds(String password) {
    var hasLetter = false;
    var hasDigit = false;
    var hasSymbol = false;

    for (final rune in password.runes) {
      final char = String.fromCharCode(rune);
      if (_letter.hasMatch(char)) {
        hasLetter = true;
      } else if (_digit.hasMatch(char)) {
        hasDigit = true;
      } else {
        hasSymbol = true;
      }
    }

    return (hasLetter ? 1 : 0) + (hasDigit ? 1 : 0) + (hasSymbol ? 1 : 0);
  }
}

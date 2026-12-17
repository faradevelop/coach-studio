import 'package:coach_studio/features/authentication/domain/entities/auth_user.dart';

/// Monogram shown in the profile avatar: first letter of the first name and
/// of the last name, separated by a space (e.g. `پ ن`).
///
/// Falls back to the first two letters of [AuthUser.displayName] for users
/// without both names (legacy accounts).
String profileInitials(AuthUser user) {
  final first = _firstLetter(user.firstName);
  final last = _firstLetter(user.lastName);
  if (first.isNotEmpty && last.isNotEmpty) return '$first $last';

  final name = user.displayName.trim();
  return String.fromCharCodes(name.runes.take(2));
}

String _firstLetter(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? '' : String.fromCharCode(trimmed.runes.first);
}

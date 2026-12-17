/// Static app identity shown in the UI (settings footer).
///
/// Update [version] / [edition] on each release. (Kept as a constant on
/// purpose: no runtime package is needed just to print the label.)
abstract final class AppInfo {
  AppInfo._();

  static const String name = 'Coach Studio';
  static const String version = '0.9.0';
  static const String edition = '2026 Edition';

  /// e.g. `Coach Studio • v2.6.0 (2026 Edition)`
  static const String versionLabel = '$name • v$version ($edition)';
}

import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Shadow tokens for Coach Studio.
///
/// Shadows are intentionally subtle and compact.
/// The goal is to communicate elevation, not create a visible glow
/// around every surface.
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> none = [];

  // ---------------------------------------------------------------------------
  // Surfaces
  // ---------------------------------------------------------------------------

  /// Default elevation for cards and elevated surfaces.
  ///
  /// Small vertical offset + low opacity creates a clean, modern separation
  /// from the background without a large diffuse halo.
  static final List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.textPrimary.withValues(alpha: 0.045),
      blurRadius: 10,
      spreadRadius: -1,
      offset: const Offset(0, 3),
    ),
  ];

  /// Slightly stronger elevation for important floating surfaces.
  ///
  /// Used for floating navigation, dialogs and bottom sheets.
  static final List<BoxShadow> overlay = [
    BoxShadow(
      color: AppColors.textPrimary.withValues(alpha: 0.075),
      blurRadius: 16,
      spreadRadius: -2,
      offset: const Offset(0, 6),
    ),
  ];

  /// Soft, wide shadow under the dashboard hero card.
  static final List<BoxShadow> hero = [
    BoxShadow(
      color: AppColors.textPrimary.withValues(alpha: 0.08),
      blurRadius: 40,
      spreadRadius: -12,
      offset: const Offset(0, 18),
    ),
  ];

  /// Floating bottom-navigation "island".
  static final List<BoxShadow> island = [
    BoxShadow(
      color: AppColors.textPrimary.withValues(alpha: 0.22),
      blurRadius: 44,
      spreadRadius: -10,
      offset: const Offset(0, 20),
    ),
  ];

  // ---------------------------------------------------------------------------
  // Brand effects
  // ---------------------------------------------------------------------------

  /// Subtle orange accent glow for primary actions.
  ///
  /// This is intentionally much weaker than a traditional "glow".
  static final List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.18),
      blurRadius: 10,
      spreadRadius: -2,
      offset: const Offset(0, 4),
    ),
  ];

  /// Strong orange "aura" for gradient CTAs (hero action, submit buttons,
  /// active nav pill, brand badge).
  static final List<BoxShadow> orangeAura = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.45),
      blurRadius: 28,
      spreadRadius: -6,
      offset: const Offset(0, 14),
    ),
  ];

  /// Subtle accent glow for secondary/accent actions.
  static final List<BoxShadow> accentGlow = [
    BoxShadow(
      color: AppColors.accent.withValues(alpha: 0.16),
      blurRadius: 10,
      spreadRadius: -2,
      offset: const Offset(0, 4),
    ),
  ];
}

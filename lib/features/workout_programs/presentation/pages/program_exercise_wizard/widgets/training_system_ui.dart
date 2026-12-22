import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/training_system.dart';
import 'package:material_ui/material_ui.dart';

/// Colors of a training-system card.
class TrainingSystemStyle {
  /// Border and check color of the selected card.
  final Color accent;

  /// Fill of the selected card.
  final Color soft;

  /// Fill of the icon tile when the card is selected.
  final Color iconTile;

  const TrainingSystemStyle({
    required this.accent,
    required this.soft,
    required this.iconTile,
  });
}

/// Presentation data of [TrainingSystem] (kept out of the domain enum).
///
/// Every getter is an exhaustive `switch`: adding a new system to the enum
/// fails compilation here until its icon, description and style are defined,
/// and the wizard's system list (built from `TrainingSystem.values`) picks
/// it up automatically.
extension TrainingSystemUi on TrainingSystem {
  AppIconData get icon => switch (this) {
    TrainingSystem.normal => AppIcons.layers,
    TrainingSystem.superSet => AppIcons.flash,
  };

  String get description => switch (this) {
    TrainingSystem.normal => 'اجرای تک‌حرکتی با استراحت استاندارد بین ست‌ها',
    TrainingSystem.superSet => 'اجرای ۲ حرکت پشت‌سرهم بدون استراحت',
  };

  TrainingSystemStyle get style => switch (this) {
    TrainingSystem.normal => const TrainingSystemStyle(
      accent: AppColors.accentDark,
      soft: AppColors.accentSoft,
      iconTile: AppColors.secondary,
    ),
    TrainingSystem.superSet => const TrainingSystemStyle(
      accent: AppColors.primary,
      soft: AppColors.primarySoft,
      iconTile: AppColors.primary,
    ),
  };
}

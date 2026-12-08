import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';

/// Rounded-square tinted tile hosting a row/tile icon.
class SettingsIconTile extends StatelessWidget {
  final Widget icon;
  final Color background;
  final double size;

  const SettingsIconTile({
    super.key,
    required this.icon,
    required this.background,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      child: icon,
    );
  }
}

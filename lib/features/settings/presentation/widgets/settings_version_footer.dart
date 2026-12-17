import 'package:coach_studio/core/constants/app_info.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Centered app signature, e.g. `Coach Studio • v2.6.0 (2026 Edition)`.
class SettingsVersionFooter extends StatelessWidget {
  const SettingsVersionFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Text(
        AppInfo.versionLabel,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        style: AppTextStyles.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:material_ui/material_ui.dart';

/// Large bento card that stacks [rows] separated by hairline dividers.
class SettingsInfoCard extends StatelessWidget {
  final List<Widget> rows;

  const SettingsInfoCard({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      radius: AppRadius.xxl,
      padding: const EdgeInsets.all(8),
      shadows: AppShadows.bento,
      borderColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.surfaceVariant,
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}

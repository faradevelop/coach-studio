import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class PdfActionButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onTap;

  const PdfActionButton({
    super.key,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !enabled,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 64,
          height: 38,
          padding: const EdgeInsets.fromLTRB(8, 10, 10, 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.full),
            //border: Border.all(color: AppColors.outline),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              AppIcon(
                icon: AppIcons.pdf,
                size: 16,
                color: AppColors.primary,
                strokeWidth: 2,
              ),
              SizedBox(width: 4),
              Text(
                'PDF',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

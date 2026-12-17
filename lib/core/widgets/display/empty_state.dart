import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_spacing.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class EmptyState extends StatelessWidget {
  final Widget icon;
  final String message;
  final String? caption;
  final bool isTransparent;
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.caption,
    this.isTransparent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 16),
      decoration: BoxDecoration(
        color: isTransparent ? Colors.transparent : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: isTransparent ? null : AppShadows.card,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 74,
            height: 74,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: icon,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            message,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (caption != null && caption!.isNotEmpty) ...[
            SizedBox(height: 6),
            Text(
              caption!,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: AppTextStyles.caption,
            ),
          ],
        ],
      ),
    );
  }
}

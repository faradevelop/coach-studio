import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Section title (Persian, reading-start side) with a small English tag on
/// the opposite side, e.g. "اطلاعات حساب کاربری" … "ACCOUNT INFO".
class SettingsSectionHeader extends StatelessWidget {
  final String title;
  final String tag;
  final Color tagColor;

  const SettingsSectionHeader({
    super.key,
    required this.title,
    required this.tag,
    required this.tagColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTextStyles.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            tag,
            textDirection: TextDirection.ltr,
            style: AppTextStyles.caption.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: tagColor,
            ),
          ),
        ],
      ),
    );
  }
}

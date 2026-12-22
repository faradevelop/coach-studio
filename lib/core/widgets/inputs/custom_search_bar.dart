import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class CustomSearchBar extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final Function(String) onChanged;

  const CustomSearchBar({
    super.key,
    required this.hint,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.outline, width: 1),
        boxShadow: AppShadows.card,
      ),
      child: TextField(
        controller: controller,
        cursorColor: AppColors.primary,
        style: AppTextStyles.body.copyWith(fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.bodySmall,
          suffixIcon: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: const AppIcon(
              icon: AppIcons.search,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          // The bar draws its own pill surface, so the shared input
          // theme's fill/borders are switched off here.
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsetsGeometry.fromLTRB(2, 11, 18, 0),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

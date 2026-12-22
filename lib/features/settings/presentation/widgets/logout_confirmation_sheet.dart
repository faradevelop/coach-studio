import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/sheets/app_confirm_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Sign-out confirmation as a bottom sheet (used by the settings page).
///
/// The older `LogoutConfirmationDialog` is intentionally kept: the admin
/// shell still uses it.
abstract final class LogoutConfirmationSheet {
  LogoutConfirmationSheet._();

  /// Resolves to `true` only when the user confirmed.
  static Future<bool> show(BuildContext context, {required String userName}) {
    return AppConfirmBottomSheet.show(
      context: context,
      icon: AppIcon(
        icon: AppIcons.logout,
        size: 28,
        color: AppColors.rose,
        strokeWidth: 2,
      ),
      iconBackground: AppColors.roseSoft,
      title: 'خروج از حساب کاربری',
      message: TextSpan(
        children: [
          const TextSpan(text: 'آیا مطمئن هستید که می‌خواهید از حساب مربیگری '),
          TextSpan(
            text: userName,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const TextSpan(text: ' خارج شوید؟'),
        ],
      ),
      confirmText: 'بله، خروج از حساب',
      confirmVariant: AppButtonVariant.rose,
    );
  }
}

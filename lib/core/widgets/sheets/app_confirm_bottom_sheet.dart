import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/sheets/app_bottom_sheet_frame.dart';
import 'package:material_ui/material_ui.dart';

/// Centered two-button confirmation sheet (icon, title, message).
///
/// Bottom-sheet counterpart of `AppConfirmDialog`. [show] resolves to
/// `true` when confirmed and `false` when cancelled or dismissed
/// (barrier tap / drag / system back).
///
/// [message] is an [InlineSpan] so callers can emphasize part of it (e.g. a
/// user name) without this widget knowing about their content.
class AppConfirmBottomSheet extends StatelessWidget {
  final Widget icon;
  final Color iconBackground;
  final String title;
  final InlineSpan message;
  final String confirmText;
  final String cancelText;
  final AppButtonVariant confirmVariant;

  const AppConfirmBottomSheet({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.confirmText,
    this.cancelText = 'انصراف',
    this.iconBackground = AppColors.primarySoft,
    this.confirmVariant = AppButtonVariant.primary,
  });

  static Future<bool> show({
    required BuildContext context,
    required Widget icon,
    required String title,
    required InlineSpan message,
    required String confirmText,
    String cancelText = 'انصراف',
    Color iconBackground = AppColors.primarySoft,
    AppButtonVariant confirmVariant = AppButtonVariant.primary,
  }) async {
    final result = await AppBottomSheetFrame.show<bool>(
      context: context,
      builder: (_) => AppConfirmBottomSheet(
        icon: icon,
        iconBackground: iconBackground,
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        confirmVariant: confirmVariant,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
              child: icon,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleMedium.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text.rich(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitle.copyWith(
                fontSize: 12.5,
                height: 1.75,
              ),
            ),
          ),
          const SizedBox(height: 22),
          // First child sits at the reading-start edge (right in RTL).
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: cancelText,
                  variant: AppButtonVariant.neutral,
                  textStyle: AppButton.sheetLabel,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  text: confirmText,
                  variant: confirmVariant,
                  textStyle: AppButton.sheetLabel,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

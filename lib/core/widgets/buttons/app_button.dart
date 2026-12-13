import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

/// Visual role of an [AppButton].
enum AppButtonVariant {
  /// Main call to action (orange, filled). Default.
  primary,

  /// Secondary action (white, indigo outline).
  secondary,

  /// Sparse highlight action (indigo, filled).
  accent,

  /// Destructive action (red, filled), e.g. delete / logout.
  destructive,

  /// Strong neutral action (navy, filled), e.g. "update password".
  dark,

  /// Quiet neutral action (light gray, filled), e.g. "cancel" in sheets.
  neutral,

  /// Soft-danger action (rose, filled), e.g. confirming sign-out.
  rose,
}

/// Height preset of an [AppButton].
enum AppButtonSize {
  /// 48 — forms and page-level actions. Default.
  regular,

  /// 42 — dialogs and bottom sheets.
  compact,
}

/// Shared button. Existing call sites (`text`, `onPressed`, `isLoading`)
/// are unchanged and render as the primary variant.
///
/// States: default / pressed / focused (Material overlays), disabled
/// (`onPressed == null`) and loading (`isLoading`). While loading the
/// button keeps its own color (instead of turning grey) and ignores taps.
class AppButton extends StatelessWidget {
  /// Label style used by buttons inside bottom sheets (smaller + bolder).
  static const TextStyle sheetLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
  );

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final double? width;

  /// Optional icon shown before [text].
  final Widget? rightIcon;

  /// Optional icon shown after [text].
  final Widget? leftIcon;

  /// Optional label style tweaks (size / weight). The color always comes
  /// from the variant, whatever this style says.
  final TextStyle? textStyle;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.textStyle,
    this.width = double.infinity,
    this.rightIcon,
    this.leftIcon,
  });

  Color get _background => switch (variant) {
    AppButtonVariant.primary => AppColors.primary,
    AppButtonVariant.secondary => AppColors.surface,
    AppButtonVariant.accent => AppColors.accent,
    AppButtonVariant.destructive => AppColors.error,
    AppButtonVariant.dark => AppColors.secondary,
    AppButtonVariant.neutral => AppColors.surfaceVariant,
    AppButtonVariant.rose => AppColors.rose,
  };

  Color get _foreground => switch (variant) {
    AppButtonVariant.primary => AppColors.onPrimary,
    AppButtonVariant.secondary => AppColors.accent,
    AppButtonVariant.accent => AppColors.onPrimary,
    AppButtonVariant.destructive => AppColors.onError,
    AppButtonVariant.dark => AppColors.onSecondary,
    AppButtonVariant.neutral => AppColors.textPrimary,
    AppButtonVariant.rose => AppColors.onRose,
  };

  bool get _isOutlined => variant == AppButtonVariant.secondary;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;
    // A loading button looks "busy", not "disabled".
    final showDisabledLook = onPressed == null && !isLoading;

    final foreground = showDisabledLook
        ? AppColors.textPrimary.withValues(alpha: 0.45)
        : _foreground;
    final background = showDisabledLook
        ? (_isOutlined ? AppColors.surface : AppColors.disabled)
        : _background;
    final borderColor = showDisabledLook
        ? AppColors.disabled
        : AppColors.accent;

    final style = FilledButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
      disabledBackgroundColor: background,
      disabledForegroundColor: foreground,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      minimumSize: Size(0, size == AppButtonSize.regular ? 48 : 42),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      alignment: Alignment.center,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
        side: _isOutlined
            ? BorderSide(color: borderColor, width: 1.5)
            : BorderSide.none,
      ),
    );

    final label = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: AppTextStyles.button
          .merge(textStyle)
          .copyWith(
            color: foreground,
            height: 1.2,
            leadingDistribution: TextLeadingDistribution.even,
          ),
    );

    return SizedBox(
      width: width,
      height: size == AppButtonSize.regular ? 48 : 42,
      child: FilledButton(
        onPressed: isDisabled ? null : onPressed,
        style: style,
        child: isLoading
            ? LoadingAnimationWidget.waveDots(color: foreground, size: 24)
            : ((rightIcon == null && leftIcon == null)
                  ? label
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (rightIcon != null) ...[
                          rightIcon!,
                          const SizedBox(width: 8),
                        ],
                        label,
                        if (leftIcon != null) ...[
                          const SizedBox(width: 8),
                          leftIcon!,
                        ],
                      ],
                    )),
      ),
    );
  }
}

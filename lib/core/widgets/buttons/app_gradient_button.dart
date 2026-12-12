import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Full-width primary CTA with the orange gradient and aura shadow
/// (form-sheet submit buttons). While [isLoading] it keeps its colors,
/// shows a wave animation and ignores taps.
///
/// [icon] is an optional trailing glyph shown after the label (e.g. a
/// "next" arrow).
class AppGradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;
  final Widget? icon;

  const AppGradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.height = 50,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final disabledLook = onPressed == null && !isLoading;

    final label = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: AppTextStyles.button.copyWith(
        color: AppColors.onPrimary,
        fontWeight: FontWeight.w700,
        decoration: TextDecoration.none,
      ),
    );

    return PressableScale(
      onTap: enabled ? onPressed : null,
      semanticLabel: text,
      child: Opacity(
        opacity: disabledLook ? 0.5 : 1,
        child: Container(
          width: double.infinity,
          height: height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            gradient: AppColors.ctaGradient,
            borderRadius: BorderRadius.circular(AppRadius.button),
            boxShadow: disabledLook ? null : AppShadows.orangeAura,
          ),
          child: isLoading
              ? LoadingAnimationWidget.waveDots(
                  color: AppColors.onPrimary,
                  size: 24,
                )
              : (icon == null
                    ? label
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: label),
                          const SizedBox(width: 8),
                          icon!,
                        ],
                      )),
        ),
      ),
    );
  }
}

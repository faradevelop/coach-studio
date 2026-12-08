import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:material_ui/material_ui.dart';

/// 40px white circular icon button with hairline border and card shadow
/// (dashboard notifications, settings theme toggle).
///
/// Pass `onTap: null` for a purely visual button: it is exposed to
/// accessibility as a labelled, non-interactive element and shows no press
/// feedback.
class AppCircleIconButton extends StatelessWidget {
  final Widget child;

  /// Accessibility label (icon-only button).
  final String label;
  final VoidCallback? onTap;

  const AppCircleIconButton({
    super.key,
    required this.child,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final circle = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.outline, width: 0.7),
        boxShadow: AppShadows.card,
      ),
      child: child,
    );

    if (onTap == null) {
      return Semantics(label: label, child: circle);
    }
    return PressableScale(onTap: onTap, semanticLabel: label, child: circle);
  }
}

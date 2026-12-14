import 'dart:math' as math;

import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:material_ui/material_ui.dart';

/// The common chrome of every modal bottom sheet in the app: rounded top
/// corners, grab handle, keyboard-aware padding and scrolling when the
/// content is taller than the screen. Content is supplied via [child].
///
/// Use [show] to open it. The sheet opens on the ROOT navigator so it covers
/// the floating bottom navigation.
class AppBottomSheetFrame extends StatelessWidget {
  final Widget child;

  /// Fraction of the available height the sheet occupies.
  final double heightFactor;
  final bool hasHeightFactor;

  const AppBottomSheetFrame({
    super.key,
    required this.child,
    this.heightFactor = 1,
    this.hasHeightFactor = false,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.scrim,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxHeight;
        // Shrinks above the keyboard instead of being pushed off-screen.
        final height = hasHeightFactor
            ? math.max(
                0.0,
                math.min(
                  available * heightFactor,
                  available - keyboardInset - 12,
                ),
              )
            : null;
        return AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.only(bottom: keyboardInset),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: MaxWidthBox(
              maxWidth: AppContentWidth.form,
              alignmentGeometry: Alignment.bottomCenter,
              child: SizedBox(
                height: height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.sheet),
                    ),
                    boxShadow: AppShadows.overlay,
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 12),
                        Container(
                          width: 44,
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColors.outline,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                        ),
                        Flexible(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                            child: child,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

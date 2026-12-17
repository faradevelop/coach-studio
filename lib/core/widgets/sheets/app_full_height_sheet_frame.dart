import 'dart:math' as math;

import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:material_ui/material_ui.dart';

/// Chrome of a TALL modal bottom sheet (multi-step flows with a scrolling
/// body and a pinned footer): rounded top corners, grab handle and a FIXED
/// height, so the sheet does not jump between steps.
///
/// Unlike `AppBottomSheetFrame` (content-sized, scrolls as a whole), the
/// [child] here receives a bounded height: use `Expanded` inside it.
///
/// Opens on the ROOT navigator (covers the floating bottom navigation). The
/// root navigator is above any route-scoped Cubit provider, so callers must
/// re-provide what the content needs.
class AppFullHeightSheetFrame extends StatelessWidget {
  final Widget child;

  /// Fraction of the available height the sheet occupies.
  final double heightFactor;

  const AppFullHeightSheetFrame({
    super.key,
    required this.child,
    this.heightFactor = 0.86,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isDismissible = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.scrim,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxHeight;
        // Shrinks above the keyboard instead of being pushed off-screen.
        final height = math.max(
          0.0,
          math.min(available * heightFactor, available - keyboard - 12),
        );

        return AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.only(bottom: keyboard),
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
                      children: [
                        const SizedBox(height: 12),
                        Container(
                          width: 44,
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColors.outline,
                            borderRadius: BorderRadius.circular(
                              AppRadius.full,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Expanded(child: child),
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

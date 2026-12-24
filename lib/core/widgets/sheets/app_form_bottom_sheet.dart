import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/core/widgets/sheets/app_bottom_sheet_frame.dart';
import 'package:material_ui/material_ui.dart';

/// Shared shell of the quick "create" form sheets: grab handle, tinted
/// icon + title + subtitle header, then the form [child].
///
/// Use [show] to open it. The sheet opens on the ROOT navigator so it covers
/// the floating bottom navigation, lifts above the keyboard and scrolls when
/// the content is taller than the screen (all provided by
/// [AppBottomSheetFrame]).
///
/// With [showCloseButton] the header ends with a round ✕ that calls
/// `Navigator.maybePop` (so a surrounding `PopScope` can still block it).
class AppFormBottomSheet extends StatelessWidget {
  final Widget icon;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final String? caption;
  final Widget child;
  final bool showCloseButton;
  final bool hasHeighFactor;

  const AppFormBottomSheet({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.caption,
    required this.child,
    this.iconBackground = AppColors.primarySoft,
    this.showCloseButton = false,
    this.hasHeighFactor = false,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
  }) => AppBottomSheetFrame.show<T>(context: context, builder: builder);

  @override
  Widget build(BuildContext context) {
    return AppBottomSheetFrame(
      hasHeightFactor: hasHeighFactor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(
            icon: icon,
            iconBackground: iconBackground,
            title: title,
            subtitle: subtitle,
            caption: caption,
            showCloseButton: showCloseButton,
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final Widget icon;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final String? caption;
  final bool showCloseButton;

  const _Header({
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.showCloseButton,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
              child: icon,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.subtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            if (showCloseButton) ...[
              const SizedBox(width: 8),
              PressableScale(
                onTap: () => Navigator.of(context).maybePop(),
                semanticLabel: 'بستن',
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceVariant,
                    shape: BoxShape.circle,
                  ),
                  child: const AppIcon(
                    icon: AppIcons.close,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (caption != null) ...[
          const SizedBox(height: 6),
          Align(
            alignment: AlignmentGeometry.centerRight,
            child: Text(
              caption!,
              style: AppTextStyles.subtitle.copyWith(fontSize: 12),
            ),
          ),
        ],
      ],
    );
  }
}

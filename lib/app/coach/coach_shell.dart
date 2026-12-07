import 'dart:ui' show ImageFilter;

import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_dot_grid_background.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class ScaffoldWithBottomNav extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithBottomNav({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Shared canvas of every tab: flat background + subtle dot grid.
        const SizedBox.expand(child: AppDotGridBackground()),

        Scaffold(backgroundColor: Colors.transparent, body: navigationShell),

        // Floating glass navbar — the single blurred element in the shell.
        PositionedDirectional(
          start: 16,
          end: 16,
          bottom: 16,
          child: Center(
            child: MaxWidthBox(
              maxWidth: AppContentWidth.bottomNav,
              child: GlassBottomNav(
                currentIndex: navigationShell.currentIndex,
                onTap: (index) {
                  navigationShell.goBranch(
                    index,
                    initialLocation: index == navigationShell.currentIndex,
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Floating "island" navigation: only the active destination is expanded
/// into an orange pill with its label; the others are icon-only.
class GlassBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const GlassBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const double _radius = 30;

  // Order MUST match the StatefulShellBranch order in AppRouter.
  static const List<_NavItemData> _items = [
    _NavItemData(name: 'داشبورد', icon: HugeIcons.strokeRoundedHome04),
    _NavItemData(name: 'برنامه‌ها', icon: HugeIcons.strokeRoundedTask01),
    _NavItemData(
      name: 'ورزشکارها',
      icon: HugeIcons.strokeRoundedUserMultiple02,
    ),
    _NavItemData(name: 'حرکات', icon: HugeIcons.strokeRoundedDumbbell01),
    _NavItemData(name: 'تنظیمات', icon: HugeIcons.strokeRoundedSettings01),
  ];

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(_radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: AppShadows.island,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.88),
              borderRadius: borderRadius,
              border: Border.all(color: Colors.white.withValues(alpha: 0.95)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < _items.length; i++)
                    _NavButton(
                      data: _items[i],
                      selected: i == currentIndex,
                      onTap: () => onTap(i),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final _NavItemData data;
  final bool selected;
  final VoidCallback onTap;

  const _NavButton({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: data.name,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: selected ? 14 : 12),
        height: 44,
        decoration: BoxDecoration(
          gradient: selected ? AppColors.ctaGradient : null,
          borderRadius: BorderRadius.circular(24),
          boxShadow: selected ? AppShadows.orangeAura : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HugeIcon(
                  icon: data.icon,
                  size: selected ? 18 : 19,
                  color: selected
                      ? AppColors.onPrimary
                      : AppColors.textSecondary,
                  strokeWidth: selected ? 2.5 : 2.1,
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  alignment: AlignmentDirectional.centerStart,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: Text(
                            data.name,
                            maxLines: 1,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onPrimary,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            if (selected)
              Positioned(
                top: -4,
                child: Container(
                  width: 20,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItemData {
  final List<List<dynamic>> icon;
  final String name;

  const _NavItemData({required this.icon, required this.name});
}

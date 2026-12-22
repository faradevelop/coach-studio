import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/features/authentication/domain/entities/auth_user.dart';
import 'package:coach_studio/features/settings/domain/profile_initials.dart';
import 'package:material_ui/material_ui.dart';

/// Identity card: monogram avatar with verified badge, role chip and the
/// user's display name on a soft pastel "mesh" background.
class SettingsProfileCard extends StatelessWidget {
  final AuthUser user;

  const SettingsProfileCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppRadius.xxl);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: AppShadows.identity,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            const Positioned.fill(child: _ProfileCardBackground()),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  _Avatar(initials: profileInitials(user)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _RoleChip(label: user.role.label),
                        const SizedBox(height: 6),
                        Text(
                          user.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Inset hairline (the design's inset white ring).
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Peach glow (top-left) and sky glow (bottom-right) over a soft
/// white → blush → pale-blue diagonal, plus two flat decorative circles.
/// Positions are physical (left/right), as in the design.
class _ProfileCardBackground extends StatelessWidget {
  const _ProfileCardBackground();

  // Radius is a fraction of the shortest side; 1.6 ≈ the design's
  // "52% of the farthest corner" on this card's proportions.
  static const double _glowRadius = 1.6;

  @override
  Widget build(BuildContext context) {
    final peach = AppColors.primaryLight;
    final sky = AppColors.accent;

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.hardEdge,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.surface,
                AppColors.primarySoft.withValues(alpha: 0.4),
                AppColors.accentSoft.withValues(alpha: 0.4),
              ],
              stops: const [0, 0.6, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.76, -0.64),
              radius: _glowRadius,
              colors: [
                peach.withValues(alpha: 0.35),
                peach.withValues(alpha: 0),
              ],
              stops: const [0, 0.52],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.8, 0.76),
              radius: _glowRadius,
              colors: [sky.withValues(alpha: 0.32), sky.withValues(alpha: 0)],
              stops: const [0, 0.52],
            ),
          ),
        ),
        Positioned(
          left: -32,
          bottom: -32,
          child: _Circle(size: 112, color: sky.withValues(alpha: 0.2)),
        ),
        Positioned(
          left: 40,
          top: -24,
          child: _Circle(size: 64, color: peach.withValues(alpha: 0.3)),
        ),
      ],
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final Color color;

  const _Circle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// 64px rounded-square monogram with a gradient ring and a verified badge.
class _Avatar extends StatelessWidget {
  final String initials;

  const _Avatar({required this.initials});

  static const double _size = 64;
  static const double _badgeRing = 1.5;
  static const double _badgeSize = 24 + _badgeRing * 2;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary,
                    AppColors.primaryLight,
                    AppColors.accent,
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  initials,
                  maxLines: 1,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSecondary,
                  ),
                ),
              ),
            ),
          ),
          // Physical bottom-left corner, like the design (-left-1/-bottom-1
          // measured to the inner circle, so the white ring adds 3px).
          Positioned(
            left: -(4 + _badgeRing),
            bottom: -(4 + _badgeRing),
            child: Semantics(
              label: 'حساب تایید شده',
              child: Container(
                width: _badgeSize,
                height: _badgeSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.surface,
                    width: _badgeRing,
                  ),
                ),
                child: const AppIcon(
                  icon: AppIcons.premium,
                  size: 14,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String label;

  const _RoleChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.accentDark,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.accentDark,
            ),
          ),
        ],
      ),
    );
  }
}

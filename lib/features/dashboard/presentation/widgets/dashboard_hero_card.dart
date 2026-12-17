import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:coach_studio/features/authentication/presentation/cubit/auth_state.dart';
import 'package:coach_studio/features/dashboard/presentation/widgets/coach_illustration_painter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Pastel "mesh" hero: studio badge, greeting with the coach's first name
/// and the flat coach illustration.
class DashboardHeroCard extends StatelessWidget {
  const DashboardHeroCard({super.key});

  static const double _illustrationWidth = 138;
  static const double _illustrationHeight = 146;
  static const double _radius = 28;

  static String _greeting(int hour) {
    if (hour < 3) return 'شب بخیر';
    if (hour < 10) return 'صبح بخیر';
    if (hour < 16) return 'روز بخیر';
    if (hour < 19) return 'عصر بخیر';
    return 'شب بخیر';
  }

  @override
  Widget build(BuildContext context) {
    final greeting = _greeting(DateTime.now().hour);
    final borderRadius = BorderRadius.circular(_radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: AppShadows.hero,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            const Positioned.fill(child: _HeroBackground()),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4),
                      child: _GreetingColumn(greeting: '$greeting،'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const ExcludeSemantics(
                    child: SizedBox(
                      width: _illustrationWidth,
                      height: _illustrationHeight,
                      child: CustomPaint(painter: CoachIllustrationPainter()),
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
                      color: Colors.white.withValues(alpha: 0.9),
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

class _GreetingColumn extends StatelessWidget {
  final String greeting;

  const _GreetingColumn({required this.greeting});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StudioBadge(),
        const SizedBox(height: 8),
        Text(
          greeting,
          style: AppTextStyles.bodySmall.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        BlocSelector<AuthCubit, AuthState, String>(
          selector: (state) =>
              state is AuthAuthenticated ? state.user.firstName : '',
          builder: (context, firstName) => Text(
            firstName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.hero.copyWith(fontSize: 28, height: 1.25),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'خلاصه‌ای از وضعیت برنامه‌ها و تمرین‌های شما',
          style: AppTextStyles.bodySmall.copyWith(fontSize: 11, height: 1.6),
        ),
      ],
    );
  }
}

class _StudioBadge extends StatelessWidget {
  const _StudioBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primarySoft.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'استودیو فعال',
            style: AppTextStyles.caption.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Peach glow (top-left), sky glow (bottom-left-center) over a soft
/// white → blush → pale-blue diagonal. Positions are physical (left/right),
/// exactly as in the design, independent of text direction.
class _HeroBackground extends StatelessWidget {
  const _HeroBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                AppColors.primarySoft.withValues(alpha: 0.45),
                AppColors.accentSoft.withValues(alpha: 0.45),
              ],
              stops: const [0, 0.55, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.72, -0.5),
              radius: 1.0,
              colors: [
                AppColors.primaryLight.withValues(alpha: 0.35),
                AppColors.primaryLight.withValues(alpha: 0),
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.24, 0.7),
              radius: 0.78,
              colors: [
                AppColors.accent.withValues(alpha: 0.36),
                AppColors.accent.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

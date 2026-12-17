import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/features/settings/domain/password_strength.dart';
import 'package:material_ui/material_ui.dart';

/// Three-segment strength bar with a caption. Pure presentation of a
/// [PasswordStrength]; the rules live in [PasswordStrengthEvaluator].
class PasswordStrengthMeter extends StatelessWidget {
  final PasswordStrength strength;

  const PasswordStrengthMeter({super.key, required this.strength});

  static const int _segments = 3;

  String get _word => switch (strength) {
    PasswordStrength.empty => 'وارد نشده',
    PasswordStrength.weak => 'ضعیف',
    PasswordStrength.medium => 'متوسط',
    PasswordStrength.strong => 'قوی',
  };

  Color get _barColor => switch (strength) {
    PasswordStrength.empty => AppColors.outline,
    PasswordStrength.weak => AppColors.rose,
    PasswordStrength.medium => AppColors.primary,
    PasswordStrength.strong => AppColors.success,
  };

  /// Caption colors are the text-safe variants of the bar colors.
  Color get _labelColor => switch (strength) {
    PasswordStrength.empty => AppColors.textMuted,
    PasswordStrength.weak => AppColors.roseDark,
    PasswordStrength.medium => AppColors.primaryDark,
    PasswordStrength.strong => AppColors.successDark,
  };

  @override
  Widget build(BuildContext context) {
    final label = 'قدرت رمز عبور: $_word';

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < _segments; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < strength.level ? _barColor : AppColors.outline,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: _labelColor,
            ),
          ),
        ],
      ),
    );
  }
}

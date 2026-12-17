import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Read-only statistic: tinted icon + number on top, label at the bottom.
/// Never shows a number unless [value] is real data: while loading it
/// shows animated dots, on error a dash.
///
/// The card has no tap action by design (report-only).
class DashboardStatCard extends StatelessWidget {
  final Widget icon;
  final Color iconBackground;
  final Color accentColor;
  final String label;
  final int? value;
  final bool isLoading;
  final bool hasError;

  const DashboardStatCard({
    super.key,
    required this.icon,
    required this.iconBackground,
    required this.accentColor,
    required this.label,
    this.value,
    this.isLoading = false,
    this.hasError = false,
  });

  Widget _buildValue() {
    if (hasError) {
      return Text(
        '—',
        style: AppTextStyles.titleMedium.copyWith(
          fontSize: 22,
          height: 1,
          color: AppColors.textMuted,
        ),
      );
    }
    if (isLoading || value == null) {
      // Fixed box: keeps IntrinsicHeight (used by the stats row) safe.
      return SizedBox(
        width: 22,
        height: 22,
        child: LoadingAnimationWidget.waveDots(color: accentColor, size: 22),
      );
    }
    return Text(
      value!.persianNumber,
      style: AppTextStyles.titleMedium.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      value: hasError || isLoading || value == null
          ? null
          : value!.persianNumber,
      excludeSemantics: true,
      child: AppSurface(
        radius: AppRadius.xl,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: icon,
                ),
                _buildValue(),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

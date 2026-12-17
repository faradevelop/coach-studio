import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/features/settings/presentation/widgets/settings_icon_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Read-only "icon · label · value" row of the account info card.
///
/// A null/blank [value] renders [emptyText] in a muted style. Set [ltr] for
/// values that read left-to-right (username, phone, email); they stay
/// aligned to the reading-start edge.
class SettingsInfoRow extends StatelessWidget {
  final Widget icon;
  final String label;
  final String? value;
  final bool ltr;
  final double letterSpacing;
  final String emptyText;

  const SettingsInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
    this.letterSpacing = 0,
    this.emptyText = 'ثبت نشده',
  });

  @override
  Widget build(BuildContext context) {
    final text = value?.trim() ?? '';
    final isEmpty = text.isEmpty;

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SettingsIconTile(icon: icon, background: AppColors.primarySoft),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isEmpty ? emptyText : text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: (!isEmpty && ltr)
                      ? TextDirection.ltr
                      : TextDirection.rtl,
                  style: isEmpty
                      ? AppTextStyles.caption.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        )
                      : AppTextStyles.body.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: letterSpacing,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Small white pill that shows a value with a copy glyph. A tap copies
/// [copyValue] to the clipboard and then calls [onCopied] (the caller decides
/// how to tell the user, so this widget stays free of DI / notifications).
class CopyableValueChip extends StatelessWidget {
  final String text;

  /// What lands in the clipboard (e.g. latin digits for a phone number).
  final String copyValue;

  /// Renders [text] left-to-right (phone numbers, emails).
  final bool ltr;
  final VoidCallback? onCopied;
  final String semanticLabel;

  const CopyableValueChip({
    super.key,
    required this.text,
    required this.copyValue,
    required this.semanticLabel,
    this.ltr = true,
    this.onCopied,
  });

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: copyValue));
    onCopied?.call();
  }

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: _copy,
      semanticLabel: semanticLabel,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
                style: AppTextStyles.body.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(width: 6),
            AppIcon(
              icon: AppIcons.copy,
              size: 13,
              color: AppColors.textMuted,
              strokeWidth: 2,
            ),
          ],
        ),
      ),
    );
  }
}

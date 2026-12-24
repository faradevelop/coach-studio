import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/dialogs/app_dialog.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/generated_pdf.dart';
import 'package:coach_studio/features/workout_programs/domain/services/pdf_file_sharing_service.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_pdf_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Success dialog with save / share actions. The cubit is passed in because
/// the dialog lives on the root navigator, above the page's providers.
class PdfReadyDialog extends StatefulWidget {
  final GeneratedPdf file;
  final ProgramPdfCubit cubit;

  const PdfReadyDialog({super.key, required this.file, required this.cubit});

  @override
  State<PdfReadyDialog> createState() => _PdfReadyDialogState();
}

class _PdfReadyDialogState extends State<PdfReadyDialog> {
  /// Set after the browser refused to share the file.
  bool _manualShare = false;

  Future<void> _save() async {
    final ok = await widget.cubit.save(widget.file);
    if (!ok) sl<AppNotification>().error('ذخیره فایل ناموفق بود.');
  }

  Future<void> _share() async {
    final result = await widget.cubit.share(widget.file);
    if (result.status == PdfShareStatus.unsupported) {
      sl<AppNotification>().warning(
        'اشتراک مستقیم فایل ممکن نیست. تلگرام یا واتساپ را انتخاب کنید و '
        'فایل دانلودشده را پیوست کنید.',
      );
      if (mounted) setState(() => _manualShare = true);
      return;
    }
    if (result.status == PdfShareStatus.shared && result.textCopied) {
      sl<AppNotification>().info('متن پیام کپی شد؛ آن را در گفتگو Paste کنید.');
    }
  }

  Future<void> _shareManually(MessengerApp app) async {
    final result = await widget.cubit.shareManually(app, widget.file);
    if (!result.saved) {
      sl<AppNotification>().error('دانلود فایل ناموفق بود.');
    } else if (!result.opened) {
      sl<AppNotification>().error('باز کردن برنامه ناموفق بود.');
    } else {
      sl<AppNotification>().info('فایل دانلودشده را در گفتگو پیوست کنید.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      maxWidth: 360,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppIcon(
              icon: AppIcons.checkCircleOutline,
              size: 52,
              color: AppColors.success,
            ),
            const SizedBox(height: 12),
            Text(
              'PDF برنامه ساخته شد',
              textAlign: TextAlign.center,
              style: AppTextStyles.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              widget.file.fileName,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 20),
            AppButton(text: 'ذخیره فایل PDF', onPressed: _save),
            const SizedBox(height: 10),
            if (_manualShare) ...[
              AppButton(
                text: 'ارسال در تلگرام',
                variant: AppButtonVariant.dark,
                onPressed: () => _shareManually(MessengerApp.telegram),
              ),
              const SizedBox(height: 10),
              AppButton(
                text: 'ارسال در واتساپ',
                variant: AppButtonVariant.dark,
                onPressed: () => _shareManually(MessengerApp.whatsapp),
              ),
            ] else
              AppButton(
                text: 'اشتراک‌گذاری',
                variant: AppButtonVariant.dark,
                onPressed: _share,
              ),
            const SizedBox(height: 10),
            AppButton(
              text: 'بستن',
              variant: AppButtonVariant.neutral,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

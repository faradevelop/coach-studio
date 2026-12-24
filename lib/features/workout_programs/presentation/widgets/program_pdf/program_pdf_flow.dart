import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/sheets/app_confirm_bottom_sheet.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/athlete_info.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/generated_pdf.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program_details.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_pdf_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_pdf_state.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/workout_program_detail/widgets/pdf_loading_dialog.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_pdf/athlete_info_sheet.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_pdf/pdf_ready_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// PDF button flow: collect athlete data → generate → success dialog.
abstract final class ProgramPdfFlow {
  ProgramPdfFlow._();

  static Future<void> start(
    BuildContext context,
    WorkoutProgramDetails details,
  ) async {
    final cubit = context.read<ProgramPdfCubit>();

    final GeneratedPdf? file;
    if (details.program.isTemplate) {
      final info = await AthleteInfoSheet.show(context);
      if (info == null || !context.mounted) return;
      file = await _withLoading(context, () => cubit.generate(details, info));
    } else {
      file = await _forAssigned(context, cubit, details);
    }

    if (!context.mounted) return;

    if (file == null) {
      // Null without a failure means the coach cancelled.
      final state = cubit.state;
      if (state is ProgramPdfFailure) {
        sl<AppNotification>().error(state.message);
      }
      return;
    }

    final readyFile = file;
    await showDialog<void>(
      context: context,
      builder: (_) => PdfReadyDialog(file: readyFile, cubit: cubit),
    );
  }

  static Future<GeneratedPdf?> _forAssigned(
    BuildContext context,
    ProgramPdfCubit cubit,
    WorkoutProgramDetails details,
  ) async {
    AthleteInfo infoOf(Athlete a) => AthleteInfo.fromValues(
      fullName: a.fullName,
      height: a.heightCm,
      weight: a.weightKg,
      date: DateTime.now(),
    );

    // One loading dialog for fetch + generation, unless a warning is needed.
    final (athlete, file) = await _withLoading<(Athlete?, GeneratedPdf?)>(
      context,
      () async {
        final athlete = await cubit.loadAthlete(details.program.athleteId);
        if (athlete == null ||
            athlete.heightCm == null ||
            athlete.weightKg == null) {
          return (athlete, null);
        }
        return (athlete, await cubit.generate(details, infoOf(athlete)));
      },
    );

    if (athlete == null || file != null || !context.mounted) return file;

    final missing = [
      if (athlete.heightCm == null) 'قد',
      if (athlete.weightKg == null) 'وزن',
    ];
    // Both values exist: generation itself failed.
    if (missing.isEmpty) return null;

    final confirmed = await AppConfirmBottomSheet.show(
      context: context,
      icon: const AppIcon(
        icon: AppIcons.info,
        size: 28,
        color: AppColors.primary,
      ),
      title: 'اطلاعات ناقص',
      message: TextSpan(
        text:
            '${missing.join(' و ')} ورزشکار تکمیل نشده است و در PDF '
            'خالی («-») خواهد بود.',
      ),
      confirmText: 'ساخت PDF',
      confirmVariant: AppButtonVariant.dark,
    );
    if (!confirmed || !context.mounted) return null;

    return _withLoading(
      context,
      () => cubit.generate(details, infoOf(athlete)),
    );
  }

  static Future<T> _withLoading<T>(
    BuildContext context,
    Future<T> Function() task,
  ) async {
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => const PdfLoadingDialog(),
    );
    try {
      return await task();
    } finally {
      // Closes ONLY the loading dialog (never the page behind it).
      rootNavigator.pop();
    }
  }
}

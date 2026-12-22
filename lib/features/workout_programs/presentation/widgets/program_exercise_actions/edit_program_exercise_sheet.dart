import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/core/widgets/sheets/app_full_height_sheet_frame.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/program_exercise.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/program_exercise_details.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/program_exercise_item.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_exercise_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/exercise_config/exercise_config_form.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/exercise_config/exercise_config_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Edit sheet of an EXISTING program exercise. It shows the same shared
/// [ExerciseConfigForm] as step 3 of the add wizard.
///
/// Resolves to `true` once saved, `null` when closed without saving.
class EditProgramExerciseSheet extends StatefulWidget {
  final ProgramExerciseDetails details;

  const EditProgramExerciseSheet({super.key, required this.details});

  static Future<bool?> show(
    BuildContext context, {
    required ProgramExerciseDetails details,
  }) {
    // The sheet lives on the ROOT navigator, above the Cubit's provider,
    // so the Cubit is captured here and re-provided inside the sheet.
    final cubit = context.read<ProgramExerciseCubit>();

    return AppFullHeightSheetFrame.show<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: EditProgramExerciseSheet(details: details),
      ),
    );
  }

  @override
  State<EditProgramExerciseSheet> createState() =>
      _EditProgramExerciseSheetState();
}

class _EditProgramExerciseSheetState extends State<EditProgramExerciseSheet> {
  bool _isSubmitting = false;

  ProgramExercise get _existing => widget.details.programExercise;

  ExerciseConfigInput _buildInput() {
    return ExerciseConfigInput(
      sets: _existing.sets,
      rest: _existing.rest,
      day: _existing.day,
      trainingSystem: _existing.trainingSystem,
      items: [
        for (final itemDetails in widget.details.items)
          ExerciseConfigItemInput(
            exerciseId: itemDetails.exercise.id,
            exerciseName: itemDetails.exercise.name,
            reps: itemDetails.item.reps,
            tempo: itemDetails.item.tempo,
            description: itemDetails.item.description ?? '',
          ),
      ],
    );
  }

  Future<void> _save(ExerciseConfigResult result) async {
    final cubit = context.read<ProgramExerciseCubit>();
    final navigator = Navigator.of(context);

    setState(() => _isSubmitting = true);

    final existingItems = widget.details.items;
    // The form keeps the input order, so results line up by index.
    final items = [
      for (var i = 0; i < existingItems.length; i++)
        ProgramExerciseItem(
          id: existingItems[i].item.id,
          programExerciseId: _existing.id,
          exerciseId: existingItems[i].exercise.id,
          order: i + 1,
          reps: result.items[i].reps,
          tempo: result.items[i].tempo,
          description: result.items[i].description.isEmpty
              ? null
              : result.items[i].description,
        ),
    ];

    final updated = _existing.copyWith(
      sets: result.sets.toString(),
      rest: result.restSeconds.toString(),
      items: items,
    );

    final success = await cubit.updateProgramExercise(updated);

    if (!success) {
      sl<AppNotification>().error('ویرایش تمرین ناموفق بود.');
      if (mounted) setState(() => _isSubmitting = false);
      return;
    }

    sl<AppNotification>().success('تمرین با موفقیت ویرایش شد.');
    if (mounted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: AppFullHeightSheetFrame(
        heightFactor: 1,
        child: Column(
          children: [
            _Header(
              onClose: _isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: ExerciseConfigForm(
                input: _buildInput(),
                submitLabel: 'ذخیره تغییرات',
                isSubmitting: _isSubmitting,
                onSubmit: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback? onClose;

  const _Header({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          // Same width as the close button, so the title stays centred.
          const SizedBox(width: 40),
          Expanded(
            child: Column(
              children: [
                Text(
                  'ویرایش تمرین',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
          Opacity(
            opacity: onClose == null ? 0.5 : 1,
            child: PressableScale(
              onTap: onClose,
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
          ),
        ],
      ),
    );
  }
}

import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/inputs/app_choice_chip_row.dart';
import 'package:coach_studio/core/widgets/inputs/app_dropdown.dart';
import 'package:coach_studio/core/widgets/inputs/app_text_field.dart';
import 'package:coach_studio/core/widgets/sheets/app_form_bottom_sheet.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/program_goal.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/program_level.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Quick "new training program" sheet.
///
/// Pops the created [WorkoutProgram] on success (null when dismissed), so the
/// caller decides what happens next (e.g. open the program's detail page).
class CreateProgramSheet extends StatefulWidget {
  const CreateProgramSheet({super.key});

  static Future<WorkoutProgram?> show(BuildContext context) {
    return AppFormBottomSheet.show<WorkoutProgram>(
      context: context,
      builder: (_) => const CreateProgramSheet(),
    );
  }

  @override
  State<CreateProgramSheet> createState() => _CreateProgramSheetState();
}

class _CreateProgramSheetState extends State<CreateProgramSheet> {
  static const _daysOptions = [1, 2, 3, 4, 5, 6, 7];

  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _notes = TextEditingController();

  int _days = 3;
  ProgramGoal _goal = ProgramGoal.strength;
  ProgramLevel _level = ProgramLevel.beginner;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final cubit = context.read<WorkoutProgramCubit>();
    final notes = _notes.text.trim();

    setState(() => _isSubmitting = true);

    final created = await cubit.addProgram(
      WorkoutProgram(
        id: '',
        title: _title.text.trim(),
        goal: _goal,
        level: _level,
        daysPerWeek: _days,
        notes: notes.isEmpty ? null : notes,
        isTemplate: true,
      ),
    );

    if (created == null) {
      sl<AppNotification>().error('افزودن برنامه ناموفق بود.');
      if (mounted) setState(() => _isSubmitting = false);
      return;
    }

    sl<AppNotification>().success('برنامه با موفقیت اضافه شد.');
    if (mounted) Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: AppFormBottomSheet(
        icon: HugeIcon(
          icon: HugeIcons.strokeRoundedMagicWand01,
          size: 24,
          color: AppColors.primary,
          strokeWidth: 1.8,
        ),
        title: 'ساخت برنامه تمرینی جدید',
        subtitle: 'مشخصات پایه برنامه را تنظیم کنید',
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _title,
                label: 'عنوان برنامه',
                hint: 'مثلاً: برنامه حجمی بالاتنه',
                filled: true,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'الزامی' : null,
              ),
              const SizedBox(height: 16),
              AppChoiceChipRow<int>(
                label: 'تعداد روز در هفته',
                options: _daysOptions,
                selected: _days,
                labelBuilder: (d) => d.persianNumber,
                onChanged: _isSubmitting
                    ? (_) {}
                    : (d) => setState(() => _days = d),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppDropdown<ProgramGoal>(
                      label: 'هدف تمرین',
                      filled: true,
                      searchable: false,
                      value: _goal,
                      items: ProgramGoal.values,
                      itemLabel: (g) => g.label,
                      onChanged: _isSubmitting
                          ? null
                          : (v) {
                              if (v != null) setState(() => _goal = v);
                            },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppDropdown<ProgramLevel>(
                      label: 'سطح تمرین',
                      filled: true,
                      searchable: false,
                      value: _level,
                      items: ProgramLevel.values,
                      itemLabel: (l) => l.label,
                      onChanged: _isSubmitting
                          ? null
                          : (v) {
                              if (v != null) setState(() => _level = v);
                            },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _notes,
                label: 'توضیح',
                hint: 'توضیحات برنامه (اختیاری)',
                filled: true,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'ایجاد برنامه تمرینی',
                variant: AppButtonVariant.dark,
                textStyle: AppButton.sheetLabel,
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

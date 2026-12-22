import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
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
import 'package:material_ui/material_ui.dart';

/// "New training program" sheet; with [initialProgram] it becomes the
/// "edit program" sheet (same fields, but without the days-per-week picker:
/// days are managed from the day tabs of the details page).
///
/// Pops the created / updated [WorkoutProgram] on success (null when
/// dismissed), so the caller decides what happens next.
class CreateProgramSheet extends StatefulWidget {
  final WorkoutProgram? initialProgram;

  const CreateProgramSheet({super.key, this.initialProgram});

  static Future<WorkoutProgram?> show(BuildContext context) {
    return AppFormBottomSheet.show<WorkoutProgram>(
      context: context,
      builder: (_) => const CreateProgramSheet(),
    );
  }

  static Future<WorkoutProgram?> showEdit(
    BuildContext context,
    WorkoutProgram program,
  ) {
    return AppFormBottomSheet.show<WorkoutProgram>(
      context: context,
      builder: (_) => CreateProgramSheet(initialProgram: program),
    );
  }

  @override
  State<CreateProgramSheet> createState() => _CreateProgramSheetState();
}

class _CreateProgramSheetState extends State<CreateProgramSheet> {
  static const _daysOptions = [1, 2, 3, 4, 5, 6, 7];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _notes;

  late int _days;
  late ProgramGoal _goal;
  late ProgramLevel _level;
  bool _isSubmitting = false;

  WorkoutProgram? get _initial => widget.initialProgram;
  bool get _isEdit => _initial != null;

  @override
  void initState() {
    super.initState();
    final program = _initial;
    _title = TextEditingController(text: program?.title ?? '');
    _notes = TextEditingController(text: program?.notes ?? '');
    _days = program?.daysPerWeek ?? 3;
    _goal = program?.goal ?? ProgramGoal.strength;
    _level = program?.level ?? ProgramLevel.beginner;
  }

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
    final navigator = Navigator.of(context);
    final notes = _notes.text.trim();
    final old = _initial;

    final program = WorkoutProgram(
      id: old?.id ?? '',
      title: _title.text.trim(),
      goal: _goal,
      level: _level,
      daysPerWeek: old?.daysPerWeek ?? _days,
      notes: notes.isEmpty ? null : notes,
      isTemplate: old?.isTemplate ?? true,
      athleteId: old?.athleteId,
      athleteName: old?.athleteName,
    );

    setState(() => _isSubmitting = true);

    final WorkoutProgram? result;
    if (_isEdit) {
      final ok = await cubit.updateProgram(program);
      result = ok ? program : null;
    } else {
      result = await cubit.addProgram(program);
    }

    if (result == null) {
      sl<AppNotification>().error(
        _isEdit ? 'ویرایش برنامه ناموفق بود.' : 'افزودن برنامه ناموفق بود.',
      );
      if (mounted) setState(() => _isSubmitting = false);
      return;
    }

    sl<AppNotification>().success(
      _isEdit ? 'برنامه با موفقیت ویرایش شد.' : 'برنامه با موفقیت اضافه شد.',
    );
    if (mounted) navigator.pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: AppFormBottomSheet(
        icon: AppIcon(
          icon: _isEdit ? AppIcons.edit : AppIcons.magicWand,
          size: 24,
          color: AppColors.primary,
          strokeWidth: 1.8,
        ),
        title: _isEdit ? 'ویرایش برنامه تمرینی' : 'ساخت برنامه تمرینی جدید',
        subtitle: _isEdit
            ? 'مشخصات برنامه را ویرایش کنید'
            : 'مشخصات پایه برنامه را تنظیم کنید',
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
              if (!_isEdit) ...[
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
              ],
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
                text: _isEdit ? 'ذخیره تغییرات' : 'ایجاد برنامه تمرینی',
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

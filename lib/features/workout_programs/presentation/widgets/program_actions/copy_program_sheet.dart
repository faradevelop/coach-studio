import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/inputs/app_text_field.dart';
import 'package:coach_studio/core/widgets/sheets/app_form_bottom_sheet.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for the name of the copy, then duplicates [program].
///
/// Resolves to `true` once the copy was created (the programs list is
/// refreshed by [WorkoutProgramCubit]), `null` when dismissed.
class CopyProgramSheet extends StatefulWidget {
  final WorkoutProgram program;

  const CopyProgramSheet({super.key, required this.program});

  static Future<bool?> show(BuildContext context, WorkoutProgram program) {
    return AppFormBottomSheet.show<bool>(
      context: context,
      builder: (_) => CopyProgramSheet(program: program),
    );
  }

  @override
  State<CopyProgramSheet> createState() => _CopyProgramSheetState();
}

class _CopyProgramSheetState extends State<CopyProgramSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: '${widget.program.title} (کپی)');
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final cubit = context.read<WorkoutProgramCubit>();
    final navigator = Navigator.of(context);

    setState(() => _isSubmitting = true);

    final success = await cubit.duplicateProgram(
      widget.program.id,
      _title.text.trim(),
    );

    if (!success) {
      sl<AppNotification>().error('کپی برنامه ناموفق بود.');
      if (mounted) setState(() => _isSubmitting = false);
      return;
    }

    sl<AppNotification>().success('برنامه با موفقیت کپی شد.');
    if (mounted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: AppFormBottomSheet(
        icon: AppIcon(
          icon: AppIcons.copy,
          size: 24,
          color: AppColors.primary,
          strokeWidth: 1.8,
        ),
        title: 'ساخت کپی از برنامه',
        subtitle: 'نام برنامه‌ی جدید را وارد کنید',
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _title,
                label: 'نام برنامه',
                hint: 'نام برنامه‌ی کپی‌شده',
                filled: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!_isSubmitting) _submit();
                },
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'الزامی' : null,
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'ساخت کپی',
                isLoading: _isSubmitting,
                onPressed: _submit,
                variant: AppButtonVariant.dark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/localization/formatters/app_number_formatter.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/inputs/app_text_field.dart';
import 'package:coach_studio/core/widgets/sheets/app_form_bottom_sheet.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:coach_studio/features/athlete/presentation/cubit/athlete_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Quick "new athlete" sheet (first name, last name, optional phone).
/// Pops `true` after the athlete was created.
class CreateAthleteSheet extends StatefulWidget {
  const CreateAthleteSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return AppFormBottomSheet.show<bool>(
      context: context,
      builder: (_) => const CreateAthleteSheet(),
    );
  }

  @override
  State<CreateAthleteSheet> createState() => _CreateAthleteSheetState();
}

class _CreateAthleteSheetState extends State<CreateAthleteSheet> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _phone = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'الزامی' : null;

  /// Optional field; when filled it must look like a phone number
  /// (same rule as the full athlete form).
  String? _validatePhone(String? v) {
    final value = AppNumberFormatter.toEnglish(v).trim();
    if (value.isEmpty) return 'الزامی';
    if (value.length < 11 || !RegExp(r'^[0-9+\-\s()]+$').hasMatch(value)) {
      return 'شماره موبایل معتبر نیست';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final cubit = context.read<AthleteCubit>();
    final phone = AppNumberFormatter.toEnglish(_phone.text).trim();

    setState(() => _isSubmitting = true);

    final error = await cubit.createAthlete(
      Athlete(
        id: '',
        coachId: '',
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        phone: phone.isEmpty ? null : phone,
      ),
    );

    if (error != null) {
      sl<AppNotification>().error(error);
      if (mounted) setState(() => _isSubmitting = false);
      return;
    }

    sl<AppNotification>().success('ورزشکار با موفقیت اضافه شد.');
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: AppFormBottomSheet(
        icon: AppIcon(
          icon: AppIcons.personAdd,
          size: 24,
          color: AppColors.primary,
          strokeWidth: 1.8,
        ),
        title: 'افزودن ورزشکار جدید',
        subtitle: 'مشخصات شاگرد را برای افزودن به استودیو وارد کنید',
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _firstName,
                      label: 'نام',
                      hint: 'نام ورزشکار',

                      filled: true,
                      textInputAction: TextInputAction.next,
                      validator: _required,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _lastName,
                      label: 'نام خانوادگی',
                      hint: 'نام خانوادگی ورزشکار',

                      filled: true,
                      textInputAction: TextInputAction.next,
                      validator: _required,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phone,
                label: 'شماره موبایل',
                hint: '09120000000',
                filled: true,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!_isSubmitting) _submit();
                },
                validator: _validatePhone,
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'ثبت و افزودن به لیست ورزشکاران',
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

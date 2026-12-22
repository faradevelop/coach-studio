import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/localization/formatters/app_number_formatter.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/utils/jalali_date_input.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/inputs/app_choice_grid.dart';
import 'package:coach_studio/core/widgets/inputs/app_text_field.dart';
import 'package:coach_studio/core/widgets/sheets/app_form_bottom_sheet.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:coach_studio/features/athlete/domain/enums/gender.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// "Edit personal info" sheet: name, gender, birth date (typed, Jalali
/// `سال/ماه/روز`), phone and e-mail.
///
/// The sheet lives on the root navigator, above the page's providers, so it
/// does not read any Cubit: persistence is [onSave] (returns null on success,
/// otherwise a user-presentable error). Pops `true` once saved.
class EditAthletePersonalSheet extends StatefulWidget {
  final Athlete athlete;
  final Future<String?> Function(Athlete updated) onSave;

  const EditAthletePersonalSheet({
    super.key,
    required this.athlete,
    required this.onSave,
  });

  static Future<bool?> show(
    BuildContext context, {
    required Athlete athlete,
    required Future<String?> Function(Athlete updated) onSave,
  }) {
    return AppFormBottomSheet.show<bool>(
      context: context,
      builder: (_) =>
          EditAthletePersonalSheet(athlete: athlete, onSave: onSave),
    );
  }

  @override
  State<EditAthletePersonalSheet> createState() =>
      _EditAthletePersonalSheetState();
}

class _EditAthletePersonalSheetState extends State<EditAthletePersonalSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _birthDate;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  Gender? _gender;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final a = widget.athlete;
    _firstName = TextEditingController(text: a.firstName);
    _lastName = TextEditingController(text: a.lastName);
    _birthDate = TextEditingController(
      text: a.dateOfBirth == null
          ? ''
          : JalaliDateInput.format(a.dateOfBirth!).persianNumber,
    );
    _phone = TextEditingController(text: (a.phone ?? '').persianNumber);
    _email = TextEditingController(text: a.email ?? '');
    _gender = a.gender;
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _birthDate.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'الزامی' : null;

  String? _validatePhone(String? v) {
    final value = AppNumberFormatter.toEnglish(v).trim();
    if (value.isEmpty) return null;
    if (value.length < 11 || !RegExp(r'^[0-9+\-\s()]+$').hasMatch(value)) {
      return 'شماره تماس معتبر نیست';
    }
    return null;
  }

  String? _validateEmail(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return null;
    return value.contains('@') ? null : 'ایمیل معتبر وارد کنید';
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final navigator = Navigator.of(context);
    final phone = AppNumberFormatter.toEnglish(_phone.text).trim();
    final email = _email.text.trim();

    final updated = widget.athlete.withPersonalInfo(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      gender: _gender,
      dateOfBirth: JalaliDateInput.tryParseToDateTime(_birthDate.text),
      phone: phone.isEmpty ? null : phone,
      email: email.isEmpty ? null : email,
    );

    setState(() => _isSubmitting = true);
    final error = await widget.onSave(updated);

    if (error != null) {
      sl<AppNotification>().error(error);
      if (mounted) setState(() => _isSubmitting = false);
      return;
    }

    sl<AppNotification>().success('اطلاعات فردی ذخیره شد.');
    if (mounted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: AppFormBottomSheet(
        showCloseButton: true,
        icon: AppIcon(
          icon: AppIcons.account,
          size: 24,
          color: AppColors.primary,
          strokeWidth: 1.8,
        ),
        title: 'ویرایش اطلاعات فردی',
        subtitle: 'اطلاعات شخصی و راه‌های ارتباطی ورزشکار',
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
                      filled: true,
                      textInputAction: TextInputAction.next,
                      validator: _required,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppChoiceGrid<Gender>(
                label: 'جنسیت',
                // Female first: it sits at the reading-start edge (design).
                options: const [Gender.female, Gender.male],
                selected: _gender,
                labelBuilder: (g) => g.label,
                enabled: !_isSubmitting,
                onChanged: (g) => setState(() => _gender = g),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _birthDate,
                label: 'تاریخ تولد',
                hint: 'مثلاً: ۱۳۷۸/۰۵/۱۴',
                filled: true,
                keyboardType: TextInputType.datetime,
                textInputAction: TextInputAction.next,
                validator: JalaliDateInput.validate,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩/]')),
                  LengthLimitingTextInputFormatter(10),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phone,
                label: 'شماره تماس',
                filled: true,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: _validatePhone,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _email,
                label: 'ایمیل',
                filled: true,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: _validateEmail,
              ),
              const SizedBox(height: 24),
              AppButton(
                variant: AppButtonVariant.dark,
                text: 'ذخیره اطلاعات فردی',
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

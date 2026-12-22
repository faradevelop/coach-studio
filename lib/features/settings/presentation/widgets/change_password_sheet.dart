import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/inputs/app_text_field.dart';
import 'package:coach_studio/core/widgets/sheets/app_form_bottom_sheet.dart';
import 'package:coach_studio/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:coach_studio/features/settings/domain/password_strength.dart';
import 'package:coach_studio/features/settings/presentation/widgets/password_strength_meter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// "Change password" bottom sheet: current / new / confirm fields with a
/// live strength meter under the new password.
///
/// On success the Backend revokes ALL tokens (including this session's), so
/// [AuthCubit.changePassword] already moves the app to Unauthenticated and
/// the router returns to login; this sheet only closes itself and reports.
class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppFormBottomSheet.show<void>(
      context: context,
      builder: (_) => const ChangePasswordSheet(),
    );
  }

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? v) =>
      (v == null || v.isEmpty) ? 'الزامی' : null;

  String? _newPasswordValidator(String? v) {
    if (v == null || v.isEmpty) return 'الزامی';
    if (v.length < PasswordStrengthEvaluator.minLength) {
      return 'حداقل ۸ کاراکتر';
    }
    return null;
  }

  String? _confirmValidator(String? v) {
    if (v == null || v.isEmpty) return 'الزامی';
    if (v != _new.text) return 'رمز عبور مطابقت ندارد';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final cubit = context.read<AuthCubit>();
    final navigator = Navigator.of(context);

    setState(() => _isSubmitting = true);

    final success = await cubit.changePassword(
      _current.text,
      _new.text,
      _confirm.text,
    );

    if (success) {
      // The session is already gone (router is heading to login); close the
      // sheet if it is still on screen, then report.
      if (mounted && navigator.canPop()) navigator.pop();
      sl<AppNotification>().success(
        'رمز عبور با موفقیت تغییر کرد. لطفاً دوباره وارد شوید.',
      );
      return;
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    sl<AppNotification>().error(
      'تغییر رمز عبور ناموفق بود. رمز عبور فعلی را بررسی کنید.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: AppFormBottomSheet(
        icon: const AppIcon(
          icon: AppIcons.verifiedUser,
          size: 24,
          color: AppColors.accentDark,
        ),
        iconBackground: AppColors.accentSoft,
        title: 'تغییر رمز عبور',
        subtitle: 'یک گذرواژه قوی حداقل ۸ کاراکتری انتخاب کنید',
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _current,
                label: 'رمز عبور فعلی',
                hint: '••••••••',
                filled: true,
                obscureText: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.password],
                validator: _requiredValidator,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _new,
                label: 'رمز عبور جدید',
                hint: 'حداقل ۸ کاراکتر...',
                filled: true,
                obscureText: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: _newPasswordValidator,
              ),
              const SizedBox(height: 10),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _new,
                builder: (_, value, _) => PasswordStrengthMeter(
                  strength: PasswordStrengthEvaluator.evaluate(value.text),
                ),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _confirm,
                label: 'تکرار رمز عبور جدید',
                hint: 'رمز عبور جدید را دوباره وارد کنید',
                filled: true,
                obscureText: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onFieldSubmitted: (_) {
                  if (!_isSubmitting) _submit();
                },
                validator: _confirmValidator,
              ),
              const SizedBox(height: 22),
              AppButton(
                text: 'به‌روزرسانی رمز عبور',
                variant: AppButtonVariant.dark,
                textStyle: AppButton.sheetLabel,
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

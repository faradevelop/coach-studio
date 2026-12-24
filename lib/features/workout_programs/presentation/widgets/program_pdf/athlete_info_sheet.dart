import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/inputs/app_number_input.dart';
import 'package:coach_studio/core/widgets/inputs/app_text_field.dart';
import 'package:coach_studio/core/widgets/sheets/app_form_bottom_sheet.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/athlete_info.dart';
import 'package:material_ui/material_ui.dart';

/// Athlete data for the PDF of a general (template) program. All fields are
/// optional. Pops an [AthleteInfo], or null when dismissed.
class AthleteInfoSheet extends StatefulWidget {
  const AthleteInfoSheet({super.key});

  static Future<AthleteInfo?> show(BuildContext context) {
    return AppFormBottomSheet.show<AthleteInfo>(
      context: context,
      builder: (_) => const AthleteInfoSheet(),
    );
  }

  @override
  State<AthleteInfoSheet> createState() => _AthleteInfoSheetState();
}

class _AthleteInfoSheetState extends State<AthleteInfoSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      AthleteInfo.fromValues(
        fullName: _name.text,
        height: AppNumberInput.tryParse(_height.text)?.round(),
        weight: AppNumberInput.tryParse(_weight.text),
        date: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppFormBottomSheet(
      showCloseButton: true,
      icon: AppIcon(
        icon: AppIcons.account,
        size: 24,
        color: AppColors.primary,
        strokeWidth: 1.8,
      ),
      title: 'اطلاعات ورزشکار',
      subtitle: 'همه‌ی فیلدها اختیاری هستند.',
      caption:
          'این برنامه به ورزشکاری اختصاص داده نشده. در صورت لزوم اطلاعات ورزشکار را جهت نمایش در PDF، وارد کنید.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _name,
              label: 'نام و نام خانوادگی',
              filled: true,
            ),
            const SizedBox(height: 16),
            AppNumberInput(
              controller: _height,
              label: 'قد (سانتی‌متر)',
              min: 50,
              max: 300,
              startValue: 170,
              errorMessage: 'قد معتبر نیست',
            ),
            const SizedBox(height: 16),
            AppNumberInput(
              controller: _weight,
              label: 'وزن (کیلوگرم)',
              min: 20,
              max: 500,
              step: 0.5,
              startValue: 70,
              allowDecimal: true,
              errorMessage: 'وزن معتبر نیست',
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'ساخت PDF',
              variant: AppButtonVariant.dark,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

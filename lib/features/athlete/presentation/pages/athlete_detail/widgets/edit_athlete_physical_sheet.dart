import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/inputs/app_choice_grid.dart';
import 'package:coach_studio/core/widgets/inputs/app_choice_scroller.dart';
import 'package:coach_studio/core/widgets/inputs/app_number_input.dart';
import 'package:coach_studio/core/widgets/inputs/app_text_field.dart';
import 'package:coach_studio/core/widgets/sheets/app_form_bottom_sheet.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/program_goal.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/program_level.dart';
import 'package:material_ui/material_ui.dart';

/// "Edit physical info" sheet: height / weight (typed or stepped), goal,
/// experience level and the free-text health notes.
///
/// Same contract as `EditAthletePersonalSheet`: no Cubit access, saving goes
/// through [onSave]; pops `true` once saved.
class EditAthletePhysicalSheet extends StatefulWidget {
  final Athlete athlete;
  final Future<String?> Function(Athlete updated) onSave;

  const EditAthletePhysicalSheet({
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
          EditAthletePhysicalSheet(athlete: athlete, onSave: onSave),
    );
  }

  @override
  State<EditAthletePhysicalSheet> createState() =>
      _EditAthletePhysicalSheetState();
}

class _EditAthletePhysicalSheetState extends State<EditAthletePhysicalSheet> {
  // Goals in the design's order (strength first), rehabilitation added.
  static const _goals = [
    ProgramGoal.strength,
    ProgramGoal.hypertrophy,
    ProgramGoal.fatLoss,
    ProgramGoal.endurance,
    ProgramGoal.rehabilitation,
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _injuries;
  late final TextEditingController _limitations;
  late final TextEditingController _notes;
  ProgramGoal? _goal;
  ProgramLevel? _level;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final a = widget.athlete;
    _height = TextEditingController(text: a.heightCm?.toString() ?? '');
    _weight = TextEditingController(text: _formatWeight(a.weightKg));
    _injuries = TextEditingController(text: a.injuries ?? '');
    _limitations = TextEditingController(text: a.physicalLimitations ?? '');
    _notes = TextEditingController(text: a.coachNotes ?? '');
    _goal = a.fitnessGoal;
    _level = a.experienceLevel;
  }

  @override
  void dispose() {
    for (final c in [_height, _weight, _injuries, _limitations, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  static String _formatWeight(double? w) {
    if (w == null) return '';
    return w == w.roundToDouble() ? w.toInt().toString() : w.toString();
  }

  String? _blankToNull(String v) {
    final t = v.trim();
    return t.isEmpty ? null : t;
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final navigator = Navigator.of(context);
    final height = AppNumberInput.tryParse(_height.text);
    final weight = AppNumberInput.tryParse(_weight.text);

    final updated = widget.athlete.withPhysicalInfo(
      heightCm: height?.round(),
      weightKg: weight,
      fitnessGoal: _goal,
      experienceLevel: _level,
      injuries: _blankToNull(_injuries.text),
      physicalLimitations: _blankToNull(_limitations.text),
      coachNotes: _blankToNull(_notes.text),
    );

    setState(() => _isSubmitting = true);
    final error = await widget.onSave(updated);

    if (error != null) {
      sl<AppNotification>().error(error);
      if (mounted) setState(() => _isSubmitting = false);
      return;
    }

    sl<AppNotification>().success('وضعیت جسمانی ذخیره شد.');
    if (mounted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: AppFormBottomSheet(
        hasHeighFactor: true,
        showCloseButton: true,
        icon: const AppIcon(
          icon: AppIcons.heartMonitor,
          size: 24,
          color: AppColors.accentDark,
        ),
        iconBackground: AppColors.accentSoft,
        title: 'ویرایش وضعیت جسمانی',
        subtitle: 'قد، وزن، هدف ورزشی، سطح تجربه و یادداشت‌ها',
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppNumberInput(
                controller: _height,
                label: 'قد (سانتی‌متر)',
                min: 50,
                max: 300,
                startValue: 170,
                errorMessage: 'قد معتبر نیست',
                enabled: !_isSubmitting,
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
                enabled: !_isSubmitting,
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: AppChoiceScroller<ProgramGoal>(
                  label: 'هدف تمرینی',
                  options: _goals,
                  selected: _goal,
                  labelBuilder: (g) => g.label,
                  enabled: !_isSubmitting,
                  onChanged: (g) => setState(() => _goal = g),
                ),
              ),
              const SizedBox(height: 18),
              AppChoiceGrid<ProgramLevel>(
                label: 'سطح تجربه',
                options: ProgramLevel.values,
                selected: _level,
                columns: 3,
                tone: AppChoiceTone.accent,
                labelBuilder: (l) => l.label,
                enabled: !_isSubmitting,
                onChanged: (l) => setState(() => _level = l),
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _injuries,
                label: 'آسیب‌دیدگی‌ها',
                filled: true,
                maxLines: 3,
                // ),
                // const SizedBox(height: 16),
                // AppTextField(
                //   controller: _limitations,
                //   label: 'محدودیت‌های جسمی',
                //   filled: true,
                //   maxLines: 3,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _notes,
                label: 'یادداشت مربی',
                filled: true,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              AppButton(
                variant: AppButtonVariant.dark,
                text: 'ذخیره وضعیت جسمانی',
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

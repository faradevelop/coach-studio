import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/inputs/app_text_field.dart';
import 'package:coach_studio/core/widgets/navigation/custom_app_bar.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_update.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/exercise_info_section.dart';
import 'package:material_ui/material_ui.dart';

/// Shows ALL exercise data (read-only). Only the Persian name, Persian tips
/// and the active switch are editable, exactly what the Backend accepts for
/// a dataset exercise. Manual exercises (no `source`) are fully read-only.
///
/// Page background is provided by the hosting Scaffold (EditExercisePage).
class ExerciseForm extends StatefulWidget {
  static const int maxTips = 50;

  final Exercise exercise;
  final bool isLoading;
  final ValueChanged<ExerciseUpdate> onSubmit;

  const ExerciseForm({
    super.key,
    required this.exercise,
    required this.onSubmit,
    this.isLoading = false,
  });

  @override
  State<ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends State<ExerciseForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameFa;
  final List<TextEditingController> _tips = [];
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final fa = widget.exercise.translationFor('fa');
    _nameFa = TextEditingController(text: fa?.name ?? '');
    for (final tip in fa?.tips ?? const <String>[]) {
      _tips.add(TextEditingController(text: tip));
    }
    _isActive = widget.exercise.isActive;
  }

  @override
  void dispose() {
    _nameFa.dispose();
    for (final c in _tips) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _hasTipText => _tips.any((c) => c.text.trim().isNotEmpty);

  void _addTip() {
    if (_tips.length >= ExerciseForm.maxTips) return;
    setState(() => _tips.add(TextEditingController()));
  }

  void _removeTip(TextEditingController controller) {
    setState(() => _tips.remove(controller));
    // Dispose after the row left the tree.
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    widget.onSubmit(
      ExerciseUpdate(
        isActive: _isActive,
        nameFa: _nameFa.text.trim(),
        tipsFa: [
          for (final c in _tips)
            if (c.text.trim().isNotEmpty) c.text.trim(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;

    return SafeArea(
      child: Column(
        children: [
          MaxWidthBox(
            maxWidth: AppContentWidth.form,
            child: const InnerPagesAppBar(
              rightButton: SizedBox(width: 40),
              title: 'ویرایش تمرین',
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: MaxWidthBox(
                maxWidth: AppContentWidth.form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppSurface(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise.name,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ExerciseInfoSection(
                            exercise: exercise,
                            showTips: false,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (exercise.isFromDataset)
                      _buildEditableCard()
                    else
                      const _ReadOnlyNotice(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableCard() {
    return AppSurface(
      padding: const EdgeInsets.all(22),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('تمرین فعال باشد', style: AppTextStyles.label),
                ),
                Switch(
                  value: _isActive,
                  onChanged: widget.isLoading
                      ? null
                      : (v) => setState(() => _isActive = v),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _nameFa,
              label: 'نام فارسی',
              hint: widget.exercise.translationFor('en')?.name,
              textInputAction: TextInputAction.next,
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.length > 255) return 'حداکثر ۲۵۵ کاراکتر';
                if (value.isEmpty && _hasTipText) {
                  return 'برای ثبت نکته‌ها، نام فارسی الزامی است';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text('نکته‌های فارسی', style: AppTextStyles.label),
                ),
                Text(
                  '${_tips.length.persianNumber}/${ExerciseForm.maxTips.persianNumber}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final c in _tips)
              Padding(
                key: ObjectKey(c),
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: c,
                        maxLines: 2,
                        validator: (v) => (v ?? '').trim().length > 1000
                            ? 'حداکثر ۱۰۰۰ کاراکتر'
                            : null,
                      ),
                    ),
                    IconButton(
                      tooltip: 'حذف نکته',
                      onPressed: widget.isLoading ? null : () => _removeTip(c),
                      icon: const AppIcon(
                        icon: AppIcons.close,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            AppButton(
              text: 'افزودن نکته',
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.compact,
              onPressed:
                  (widget.isLoading || _tips.length >= ExerciseForm.maxTips)
                  ? null
                  : _addTip,
            ),
            const SizedBox(height: 28),
            AppButton(
              text: 'ذخیره',
              isLoading: widget.isLoading,
              onPressed: widget.isLoading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadOnlyNotice extends StatelessWidget {
  const _ReadOnlyNotice();

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppIcon(
            icon: AppIcons.info,
            size: 18,
            color: AppColors.accentDark,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'این یک تمرین دستی است و از اینجا قابل ویرایش نیست.',
              style: AppTextStyles.caption.copyWith(height: 1.7),
            ),
          ),
        ],
      ),
    );
  }
}

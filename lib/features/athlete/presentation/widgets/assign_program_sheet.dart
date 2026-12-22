import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/inputs/app_text_field.dart';
import 'package:coach_studio/core/widgets/inputs/custom_search_bar.dart';
import 'package:coach_studio/core/widgets/sheets/app_form_bottom_sheet.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:material_ui/material_ui.dart';

/// Two-step sheet that assigns a draft program to the athlete:
///  1. pick a program (searchable list, same look as `AssignAthleteSheet`);
///  2. confirm, with the title of the athlete's own copy
///     (default: «program title اختصاصی»).
///
/// The Backend creates an independent copy for the athlete and moves their
/// current program, if any, to the history.
///
/// No Cubit access (root navigator): assignment goes through [onAssign]
/// (null on success, otherwise an error message; a blank title is sent as
/// null so the Backend applies its own default). Pops `true` once assigned.
class AssignProgramSheet extends StatefulWidget {
  final String athleteName;
  final List<WorkoutProgram> programs;

  /// Title of the athlete's current program, when it will be replaced.
  final String? replacedProgramTitle;
  final Future<String?> Function(String sourceProgramId, String? title)
  onAssign;

  const AssignProgramSheet({
    super.key,
    required this.athleteName,
    required this.programs,
    required this.onAssign,
    this.replacedProgramTitle,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String athleteName,
    required List<WorkoutProgram> programs,
    required Future<String?> Function(String sourceProgramId, String? title)
    onAssign,
    String? replacedProgramTitle,
  }) {
    return AppFormBottomSheet.show<bool>(
      context: context,
      builder: (_) => AssignProgramSheet(
        athleteName: athleteName,
        programs: programs,
        onAssign: onAssign,
        replacedProgramTitle: replacedProgramTitle,
      ),
    );
  }

  @override
  State<AssignProgramSheet> createState() => _AssignProgramSheetState();
}

class _AssignProgramSheetState extends State<AssignProgramSheet> {
  final _searchController = TextEditingController();
  final _titleController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _query = '';
  WorkoutProgram? _selected; // null = step 1 (list)
  bool _isAssigning = false;

  @override
  void dispose() {
    _searchController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  List<WorkoutProgram> get _filtered {
    final query = _query.trim().englishNumber.toLowerCase();
    if (query.isEmpty) return widget.programs;
    return widget.programs
        .where((p) => p.title.englishNumber.toLowerCase().contains(query))
        .toList();
  }

  void _select(WorkoutProgram program) {
    FocusScope.of(context).unfocus();
    setState(() {
      _selected = program;
      _titleController.text = '${program.title}-${widget.athleteName} ';
    });
  }

  void _backToList() {
    if (_isAssigning) return;
    FocusScope.of(context).unfocus();
    setState(() => _selected = null);
  }

  Future<void> _confirm() async {
    final program = _selected;
    if (program == null || _isAssigning) return;
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final navigator = Navigator.of(context);
    final title = _titleController.text.trim();

    setState(() => _isAssigning = true);
    final error = await widget.onAssign(
      program.id,
      title.isEmpty ? null : title,
    );

    if (error != null) {
      sl<AppNotification>().error(error);
      if (mounted) setState(() => _isAssigning = false);
      return;
    }

    sl<AppNotification>().success(
      'برنامه به ${widget.athleteName} اختصاص داده شد.',
    );
    if (mounted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final replaced = widget.replacedProgramTitle;

    return PopScope(
      // System Back on step 2 returns to the list instead of closing.
      canPop: selected == null && !_isAssigning,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && selected != null) _backToList();
      },
      child: AppFormBottomSheet(
        icon: AppIcon(
          icon: AppIcons.personAdd,
          size: 24,
          color: AppColors.primary,
          strokeWidth: 1.8,
        ),
        title: 'اختصاص برنامه',
        subtitle: selected == null
            ? 'یک برنامه‌ برای «${widget.athleteName}» انتخاب کنید'
            : 'عنوان برنامه ورزشکار را بررسی و تأیید کنید',
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: selected == null
              ? _buildListStep(context)
              : _buildConfirmStep(selected, replaced),
        ),
      ),
    );
  }

  // ───────────────────────── Step 1: list ─────────────────────────

  Widget _buildListStep(BuildContext context) {
    final listHeight = (MediaQuery.sizeOf(context).height * 0.4).clamp(
      240.0,
      420.0,
    );
    final items = _filtered;

    return Column(
      key: const ValueKey('list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomSearchBar(
          hint: 'جستجوی برنامه...',
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: listHeight,
          child: items.isEmpty
              ? Center(
                  child: Text(
                    'برنامه‌ای یافت نشد!',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subtitle.copyWith(fontSize: 14),
                  ),
                )
              : ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) => _ProgramTile(
                    program: items[index],
                    onTap: () => _select(items[index]),
                  ),
                ),
        ),
      ],
    );
  }

  // ───────────────────────── Step 2: confirm ─────────────────────────

  Widget _buildConfirmStep(WorkoutProgram program, String? replaced) {
    return Form(
      key: _formKey,
      child: Column(
        key: const ValueKey('confirm'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProgramTile(program: program, onTap: null, showChevron: false),
          const SizedBox(height: 16),
          AppTextField(
            controller: _titleController,
            label: 'عنوان برنامه ورزشکار',
            hint: 'عنوان برنامه‌ی ورزشکار',
            filled: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _confirm(),
            validator: (v) => (v != null && v.trim().length > 150)
                ? 'عنوان بیش از حد طولانی است'
                : null,
          ),
          if (replaced != null) ...[
            const SizedBox(height: 12),
            _Notice(
              text:
                  'برنامه‌ی فعلی «$replaced» به سابقه‌ی ورزشکار منتقل می‌شود.',
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'بازگشت',
                  variant: AppButtonVariant.neutral,
                  textStyle: AppButton.sheetLabel,
                  onPressed: _isAssigning ? null : _backToList,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: AppButton(
                  variant: AppButtonVariant.dark,
                  text: 'تأیید و اختصاص',
                  isLoading: _isAssigning,
                  onPressed: _confirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final String text;

  const _Notice({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.accentSoft.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppIcon(
            icon: AppIcons.info,
            size: 16,
            color: AppColors.accentDark,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(
                fontSize: 11.5,
                height: 1.6,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgramTile extends StatelessWidget {
  final WorkoutProgram program;
  final VoidCallback? onTap;
  final bool showChevron;

  const _ProgramTile({
    required this.program,
    required this.onTap,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final summary =
        '${program.goal.label}  •  ${program.daysPerWeek} روز در هفته'
            .persianNumber;

    return AppSurface(
      elevated: false,
      radius: AppRadius.lg - 2,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: AppIcon(
              icon: AppIcons.programs,
              size: 20,
              color: AppColors.primary,
              strokeWidth: 2,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  program.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (showChevron) ...[
            const SizedBox(width: 8),
            const AppIcon(
              icon: AppIcons.chevronRight,
              size: 22,
              color: AppColors.textDisabled,
            ),
          ],
        ],
      ),
    );
  }
}

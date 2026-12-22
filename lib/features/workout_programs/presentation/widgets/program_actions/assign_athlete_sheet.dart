import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/localization/formatters/app_number_formatter.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/inputs/custom_search_bar.dart';
import 'package:coach_studio/core/widgets/sheets/app_form_bottom_sheet.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:coach_studio/features/athlete/presentation/cubit/athlete_cubit.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Searchable list of active athletes; tapping one assigns [program] to them.
///
/// The Backend creates an independent copy of the program for the athlete
/// (the source stays a draft) and moves the athlete's current program, if
/// any, to their history.
///
/// Resolves to `true` once the program was assigned, `null` when dismissed.
class AssignAthleteSheet extends StatefulWidget {
  final WorkoutProgram program;

  const AssignAthleteSheet({super.key, required this.program});

  static Future<bool?> show(BuildContext context, WorkoutProgram program) {
    return AppFormBottomSheet.show<bool>(
      context: context,
      builder: (_) => AssignAthleteSheet(program: program),
    );
  }

  @override
  State<AssignAthleteSheet> createState() => _AssignAthleteSheetState();
}

class _AssignAthleteSheetState extends State<AssignAthleteSheet> {
  final _searchController = TextEditingController();
  late Future<List<Athlete>> _athletes;
  String _query = '';
  String? _assigningId;

  bool get _isAssigning => _assigningId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _load() {
    _athletes = context.read<AthleteCubit>().fetchAssignableAthletes();
  }

  List<Athlete> _filter(List<Athlete> all) {
    final query = AppNumberFormatter.toEnglish(_query).trim().toLowerCase();
    if (query.isEmpty) return all;
    return all.where((a) {
      final phone = AppNumberFormatter.toEnglish(a.phone);
      return a.fullName.toLowerCase().contains(query) || phone.contains(query);
    }).toList();
  }

  Future<void> _assign(Athlete athlete) async {
    if (_isAssigning) return;
    FocusScope.of(context).unfocus();

    final athleteCubit = context.read<AthleteCubit>();
    final programCubit = context.read<WorkoutProgramCubit>();
    final navigator = Navigator.of(context);

    setState(() => _assigningId = athlete.id);
    final assignedTitle = '${widget.program.title}-${athlete.fullName}';
    final error = await athleteCubit.assignProgram(
      athlete.id,
      widget.program.id,
      assignedTitle,
    );

    if (error != null) {
      sl<AppNotification>().error(error);
      if (mounted) setState(() => _assigningId = null);
      return;
    }

    // The Backend created a new (assigned) program: bring the list up to date.
    await programCubit.refresh();

    sl<AppNotification>().success(
      'برنامه به ${athlete.fullName} اختصاص داده شد.',
    );
    if (mounted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final listHeight = (MediaQuery.sizeOf(context).height * 0.4).clamp(
      240.0,
      420.0,
    );

    return PopScope(
      canPop: !_isAssigning,
      child: AppFormBottomSheet(
        icon: AppIcon(
          icon: AppIcons.personAdd,
          size: 24,
          color: AppColors.primary,
          strokeWidth: 1.8,
        ),
        title: 'اختصاص به ورزشکار',
        subtitle: 'یک نسخه‌ی جدید از «${widget.program.title}» ساخته می‌شود',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomSearchBar(
              hint: 'جستجوی ورزشکار...',
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 14),
            SizedBox(height: listHeight, child: _buildList()),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    return FutureBuilder<List<Athlete>>(
      future: _athletes,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Center(
            child: LoadingAnimationWidget.hexagonDots(
              color: AppColors.primary,
              size: 40,
            ),
          );
        }

        if (snapshot.hasError) {
          return _InlineMessage(
            text: 'دریافت لیست ورزشکاران ناموفق بود.',
            actionLabel: 'تلاش مجدد',
            onAction: () => setState(_load),
          );
        }

        final all = snapshot.data ?? const <Athlete>[];
        final items = _filter(all);

        if (items.isEmpty) {
          return _InlineMessage(
            text: all.isEmpty
                ? 'ورزشکار فعالی وجود ندارد.'
                : 'ورزشکاری یافت نشد!',
          );
        }

        return ListView.separated(
          physics: const BouncingScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, index) {
            final athlete = items[index];
            return _AthleteTile(
              athlete: athlete,
              isAssigning: athlete.id == _assigningId,
              isDimmed: _isAssigning && athlete.id != _assigningId,
              onTap: _isAssigning ? null : () => _assign(athlete),
            );
          },
        );
      },
    );
  }
}

class _AthleteTile extends StatelessWidget {
  final Athlete athlete;
  final bool isAssigning;
  final bool isDimmed;
  final VoidCallback? onTap;

  const _AthleteTile({
    required this.athlete,
    required this.isAssigning,
    required this.isDimmed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isDimmed ? 0.5 : 1,
      child: AppSurface(
        elevated: false,
        radius: AppRadius.lg - 2,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: onTap,
        child: Row(
          children: [
            _Avatar(athlete: athlete),
            const SizedBox(width: 12),
            Expanded(child: _Info(athlete: athlete)),
            const SizedBox(width: 8),
            SizedBox(
              width: 24,
              height: 24,
              child: isAssigning
                  ? LoadingAnimationWidget.waveDots(
                      color: AppColors.primary,
                      size: 22,
                    )
                  : const AppIcon(
                      icon: AppIcons.chevronRight,
                      size: 22,
                      color: AppColors.textDisabled,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final Athlete athlete;

  const _Avatar({required this.athlete});

  static String _initials(Athlete athlete) {
    String firstLetter(String value) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? '' : String.fromCharCode(trimmed.runes.first);
    }

    final letters = [
      firstLetter(athlete.firstName),
      firstLetter(athlete.lastName),
    ].where((letter) => letter.isNotEmpty);
    return letters.isEmpty ? '؟' : letters.join(' ').toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        _initials(athlete),
        maxLines: 1,
        textDirection: TextDirection.ltr,
        style: AppTextStyles.titleMedium.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final Athlete athlete;

  const _Info({required this.athlete});

  @override
  Widget build(BuildContext context) {
    final currentProgram = athlete.currentAssignment?.program?.title;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          athlete.fullName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.titleMedium.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'برنامه فعلی: ${(currentProgram != null && currentProgram.trim().isNotEmpty) ? currentProgram : "بدون برنامه"} ',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Compact message (+ optional action) for the list area of the sheet.
class _InlineMessage extends StatelessWidget {
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _InlineMessage({required this.text, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.subtitle.copyWith(fontSize: 14),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            AppButton(
              text: actionLabel!,
              size: AppButtonSize.compact,
              width: 160,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

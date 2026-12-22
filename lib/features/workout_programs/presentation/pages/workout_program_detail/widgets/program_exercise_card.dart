import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/program_exercise.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/program_exercise_details.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/domain/enums/training_system.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_exercise_actions/program_exercise_actions.dart';
import 'package:material_ui/material_ui.dart';

/// One exercise block (normal or superset) of the selected day.
///
/// The card itself is NOT tappable by design: the only action is the "more"
/// button, which opens the actions sheet (edit / move / delete). Long-press
/// reordering is provided by the parent reorderable column.
class ProgramExerciseCard extends StatelessWidget {
  final ProgramExerciseDetails details;
  final WorkoutProgram program;
  final Map<int, int> dayCounts;
  final ValueChanged<int>? onMoved;

  const ProgramExerciseCard({
    super.key,
    required this.details,
    required this.program,
    this.dayCounts = const {},
    this.onMoved,
  });

  ProgramExercise get _exercise => details.programExercise;

  /// Same rule as the PDF builder.
  bool get _isSuperset =>
      _exercise.trainingSystem == TrainingSystem.superSet &&
      details.items.length == 2;

  /// Block letter shown on superset rows (A1, A2 / B1, B2 ...).
  String get _blockLetter =>
      String.fromCharCode(65 + (_exercise.order - 1) % 26);

  int get _fallbackSets => int.tryParse(_exercise.sets.englishNumber) ?? 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppSurface(
        radius: AppRadius.xxl,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              number: _exercise.order,
              isSuperset: _isSuperset,
              itemsCount: details.items.length,
              onMenuTap: () => ProgramExerciseActions.showMenu(
                context,
                program: program,
                details: details,
                dayCounts: dayCounts,
                onMoved: onMoved,
              ),
            ),
            const SizedBox(height: 12),
            _ItemBox(
              isNormal: !_isSuperset,
              items: details.items,
              letter: _blockLetter,
              fallbackSets: _fallbackSets,
            ),
            const SizedBox(height: 12),
            _RestBar(rest: _exercise.rest),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Header: number · system chip · [N moves] · menu
// ─────────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final int number;
  final bool isSuperset;
  final int itemsCount;
  final VoidCallback onMenuTap;

  const _Header({
    required this.number,
    required this.isSuperset,
    required this.itemsCount,
    required this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _NumberBadge(number: number),
        const SizedBox(width: 10),
        _SystemChip(isSuperset: isSuperset),
        const SizedBox(width: 8),
        Expanded(
          child: isSuperset
              ? Text(
                  '${itemsCount.persianNumber} حرکت پشت‌سرهم',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 8),
        _MenuButton(onTap: onMenuTap),
      ],
    );
  }
}

class _NumberBadge extends StatelessWidget {
  final int number;

  const _NumberBadge({required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text(
        number.persianNumber,
        style: AppTextStyles.label.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.onPrimary,
          height: 1.2,
        ),
      ),
    );
  }
}

class _SystemChip extends StatelessWidget {
  final bool isSuperset;

  const _SystemChip({required this.isSuperset});

  @override
  Widget build(BuildContext context) {
    final foreground = isSuperset ? AppColors.primary : AppColors.secondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isSuperset ? AppColors.primarySoft : AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          isSuperset
              ? const AppIcon(
                  icon: AppIcons.bolt,
                  size: 15,
                  color: AppColors.primary,
                )
              : AppIcon(
                  icon: AppIcons.layers,
                  size: 14,
                  color: AppColors.accentDark,
                  strokeWidth: 2.2,
                ),
          const SizedBox(width: 6),
          Text(
            isSuperset
                ? TrainingSystem.superSet.label
                : TrainingSystem.normal.label,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: foreground,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final VoidCallback onTap;

  const _MenuButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: 'گزینه‌های تمرین',
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.surfaceVariant,
          shape: BoxShape.circle,
        ),
        child: AppIcon(
          icon: AppIcons.moreHorizontal,
          size: 16,
          color: AppColors.primary,
          strokeWidth: 2,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Bodies
// ─────────────────────────────────────────────────────────────────────────

class _ItemBox extends StatelessWidget {
  final List<ProgramExerciseItemDetails> items;
  final String letter;
  final int fallbackSets;
  final bool isNormal;

  const _ItemBox({
    required this.items,
    required this.letter,
    required this.fallbackSets,
    this.isNormal = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 0.9,
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Padding(
              padding: const EdgeInsets.all(14),
              child: _ItemContent(
                itemDetails: items[i],
                fallbackSets: fallbackSets,
                badge: '$letter${i + 1}',
              ),
            ),
            if (i < items.length - 1 && !isNormal)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: const _SupersetLinker(),
              ),
          ],
        ],
      ),
    );
  }
}

class _SupersetLinker extends StatelessWidget {
  const _SupersetLinker();

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Container(
        height: 1,
        color: AppColors.primary.withValues(alpha: 0.2),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          line,
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppIcon(
                  icon: AppIcons.swapVertical,
                  size: 12,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  'بلافاصله حرکت بعدی',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          line,
        ],
      ),
    );
  }
}

/// Name · note · sets chip, then the per-set reps (and tempo when set).
class _ItemContent extends StatelessWidget {
  final ProgramExerciseItemDetails itemDetails;
  final int fallbackSets;

  /// Superset row label (A1, A2 ...). Null for normal blocks.
  final String? badge;

  const _ItemContent({
    required this.itemDetails,
    required this.fallbackSets,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final item = itemDetails.item;
    final note = item.description?.trim();
    final hasNote = note != null && note.isNotEmpty;
    final tempo = item.tempo.trim();
    final hasTempo = tempo.isNotEmpty && tempo != '-';
    final setsCount = item.reps.isEmpty ? fallbackSets : item.reps.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                itemDetails.exercise.name,
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
            ),
            _SetsChip(count: setsCount),
          ],
        ),
        if (hasNote) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppIcon(
                icon: AppIcons.notes,
                size: 13,
                color: AppColors.accentDark,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  note,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'تکرار:',
              style: AppTextStyles.caption.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            for (var i = 0; i < item.reps.length; i++)
              _RepPill(setIndex: i + 1, reps: item.reps[i]),
            if (hasTempo) _TempoPill(tempo: tempo),
          ],
        ),
      ],
    );
  }
}

// class _LetterBadge extends StatelessWidget {
//   final String text;

//   const _LetterBadge({required this.text});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 24,
//       height: 24,
//       alignment: Alignment.center,
//       decoration: BoxDecoration(
//         color: AppColors.primarySoft,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Text(
//         text,
//         textDirection: TextDirection.ltr,
//         style: AppTextStyles.caption.copyWith(
//           fontSize: 10.5,
//           fontWeight: FontWeight.w800,
//           color: AppColors.primary,
//           height: 1.2,
//         ),
//       ),
//     );
//   }
//}

class _SetsChip extends StatelessWidget {
  final int count;

  const _SetsChip({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(
        '${count.persianNumber} ست',
        style: AppTextStyles.caption.copyWith(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          height: 1.3,
        ),
      ),
    );
  }
}

class _RepPill extends StatelessWidget {
  final int setIndex;
  final String reps;

  const _RepPill({required this.setIndex, required this.reps});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accentSoft.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'ست ${setIndex.persianNumber}:',
            style: AppTextStyles.caption.copyWith(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: AppColors.accentDark,
              height: 1.3,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            reps.persianNumber,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _TempoPill extends StatelessWidget {
  final String tempo;

  const _TempoPill({required this.tempo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            icon: AppIcons.tempo,
            size: 12,
            color: AppColors.primaryDark,
            strokeWidth: 2,
          ),
          const SizedBox(width: 4),
          Text(
            'تمپو ${tempo.persianNumber}',
            style: AppTextStyles.caption.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Rest bar
// ─────────────────────────────────────────────────────────────────────────

class _RestBar extends StatelessWidget {
  final String rest;

  const _RestBar({required this.rest});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppRadius.md + 4),
      ),
      child: Row(
        children: [
          AppIcon(
            icon: AppIcons.timer,
            size: 16,
            color: AppColors.accentDark,
            strokeWidth: 1.8,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'استراحت',
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '${rest.persianNumber} ثانیه',
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

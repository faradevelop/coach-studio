import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_status_chip.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Athlete list card. The card itself is NOT tappable by design; the only
/// action is the "ویرایش" button, which opens the athlete detail page.
class AthleteCard extends StatelessWidget {
  /// Fixed height the list grid should reserve for one card (incl. margins).
  static const double extent = 168;

  final Athlete athlete;
  final VoidCallback onEdit;

  const AthleteCard({super.key, required this.athlete, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AppSurface(
        padding: const EdgeInsets.all(20),
        radius: AppRadius.xxl,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(athlete: athlete),
            _Footer(athlete: athlete, onEdit: onEdit),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final Athlete athlete;
  const _Header({required this.athlete});

  @override
  Widget build(BuildContext context) {
    final phone = athlete.phone;
    final hasPhone = phone != null && phone.trim().isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Avatar(athlete: athlete),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      athlete.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppStatusChip(
                    label: athlete.isArchived ? 'بایگانی' : 'فعال',
                    type: athlete.isArchived
                        ? AppStatusType.warning
                        : AppStatusType.info,
                  ),
                ],
              ),
              if (hasPhone) ...[
                const SizedBox(height: 8),
                _PhoneChip(phone: phone.trim()),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  final Athlete athlete;
  const _Avatar({required this.athlete});

  static const double _size = 56;

  /// First letters of first + last name; falls back to the first two letters
  /// of whatever name exists (e.g. "sara" -> "SA").
  static String _initials(Athlete a) {
    String first(String v) {
      final t = v.trim();
      return t.isEmpty ? '' : String.fromCharCode(t.runes.first);
    }

    final f = first(a.firstName);
    final l = first(a.lastName);
    final raw = (f.isNotEmpty && l.isNotEmpty)
        ? '$f $l'
        : String.fromCharCodes(a.fullName.trim().runes.take(2));
    return raw.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // color: AppColors.primarySoft,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    //AppColors.surface,
                    AppColors.primarySoft,
                    AppColors.accentSoft,
                  ],
                  stops: const [0.5, 1.5],
                ),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.primaryLight, width: 0.8),
              ),
              child: Text(
                _initials(athlete),
                maxLines: 1,
                textDirection: TextDirection.ltr,
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -3,
            start: -3,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: athlete.isArchived
                    ? AppColors.textMuted
                    : AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 2.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneChip extends StatelessWidget {
  final String phone;
  const _PhoneChip({required this.phone});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.accentSoft.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppRadius.sm + 3),
          border: Border.all(color: AppColors.accentSoft, width: 0.3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HugeIcon(
              icon: HugeIcons.strokeRoundedCall02,
              size: 14,
              color: AppColors.accentDark,
              strokeWidth: 2,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                phone.persianNumber,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final Athlete athlete;
  final VoidCallback onEdit;
  const _Footer({required this.athlete, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final title = athlete.currentAssignment?.program?.title;
    final hasProgram = (title != null && title.trim().isNotEmpty);

    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: hasProgram ? AppColors.successSoft : AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: HugeIcon(
            icon: hasProgram
                ? HugeIcons.strokeRoundedNoteDone
                : HugeIcons.strokeRoundedNoteRemove,
            size: 16,
            color: hasProgram ? AppColors.successDark : AppColors.primary,
            strokeWidth: 2,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                athlete.isArchived ? 'آخرین برنامه' : 'برنامه فعال',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                hasProgram ? title : 'بدون برنامه',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _EditButton(onTap: onEdit),
      ],
    );
  }
}

class _EditButton extends StatelessWidget {
  final VoidCallback onTap;

  const _EditButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: 'ویرایش',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.accentSoft,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedEdit02,
              size: 15,
              color: AppColors.accentDark,
              strokeWidth: 2,
            ),
            const SizedBox(width: 6),
            Text(
              'ویرایش',
              style: AppTextStyles.body.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.accentDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

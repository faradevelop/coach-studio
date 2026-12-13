import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/localization/formatters/app_date_formatter.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/copyable_value_chip.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail/widgets/athlete_section_card.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Gender, birth date, phone and e-mail, with its own "edit" action.
/// [onEdit] is null for archived athletes (editing is disabled for them).
class AthletePersonalInfoCard extends StatelessWidget {
  final Athlete athlete;
  final VoidCallback? onEdit;

  const AthletePersonalInfoCard({
    super.key,
    required this.athlete,
    required this.onEdit,
  });

  void _copied(String what) =>
      sl<AppNotification>().success('$what کپی شد.');

  @override
  Widget build(BuildContext context) {
    final a = athlete;
    final dob = a.dateOfBirth;
    final phone = a.phone?.trim() ?? '';
    final email = a.email?.trim() ?? '';

    return AthleteSectionCard(
      title: 'اطلاعات فردی',
      barColor: AppColors.primary,
      trailing: AthleteEditChip(
        onTap: onEdit,
        foreground: AppColors.primary,
        background: AppColors.primarySoft,
        semanticLabel: 'ویرایش اطلاعات فردی',
      ),
      child: AthleteInnerSurface(
        child: Column(
          children: [
            _InfoRow(
              icon: HugeIcons.strokeRoundedUserAccount,
              iconColor: AppColors.primary,
              label: 'جنسیت',
              value: _Text(a.gender?.label),
            ),
            const _RowDivider(),
            _InfoRow(
              icon: HugeIcons.strokeRoundedCalendar03,
              iconColor: AppColors.accentDark,
              label: 'تاریخ تولد',
              value: dob != null
                  ? _Text(
                      '${AppDateFormatter.toPersianDate(dob)} (${a.age} سال)'
                          .persianNumber,
                    )
                  : (onEdit == null
                        ? const _Text(null)
                        : _AddBirthDateButton(onTap: onEdit!)),
            ),
            const _RowDivider(),
            _InfoRow(
              icon: HugeIcons.strokeRoundedSmartphone,
              iconColor: AppColors.accentDark,
              label: 'شماره تماس',
              value: phone.isEmpty
                  ? const _Text(null)
                  : CopyableValueChip(
                      text: phone.persianNumber,
                      copyValue: phone.englishNumber,
                      semanticLabel: 'کپی شماره تماس',
                      onCopied: () => _copied('شماره تماس'),
                    ),
            ),
            const _RowDivider(),
            _InfoRow(
              icon: HugeIcons.strokeRoundedMail01,
              iconColor: AppColors.primary,
              label: 'ایمیل',
              value: email.isEmpty
                  ? const _Text(null)
                  : CopyableValueChip(
                      text: email,
                      copyValue: email,
                      semanticLabel: 'کپی ایمیل',
                      onCopied: () => _copied('ایمیل'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final List<List<dynamic>> icon;
  final Color iconColor;
  final String label;
  final Widget value;

  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          AthleteIconTile(
            background: AppColors.surface,
            icon: HugeIcon(
              icon: icon,
              size: 16,
              color: iconColor,
              strokeWidth: 2,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: value,
            ),
          ),
        ],
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    color: AppColors.outline.withValues(alpha: 0.7),
  );
}

class _Text extends StatelessWidget {
  final String? text;

  const _Text(this.text);

  @override
  Widget build(BuildContext context) {
    final value = (text == null || text!.trim().isEmpty) ? '—' : text!;
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.body.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _AddBirthDateButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddBirthDateButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: 'ثبت تاریخ تولد',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          '+ ثبت تاریخ تولد',
          style: AppTextStyles.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

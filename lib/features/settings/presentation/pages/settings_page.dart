import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_spacing.dart';
import 'package:coach_studio/core/widgets/buttons/app_circle_icon_button.dart';
import 'package:coach_studio/core/widgets/display/app_header.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:coach_studio/features/authentication/domain/entities/auth_user.dart';
import 'package:coach_studio/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:coach_studio/features/authentication/presentation/cubit/auth_state.dart';
import 'package:coach_studio/features/settings/presentation/widgets/change_password_sheet.dart';
import 'package:coach_studio/features/settings/presentation/widgets/logout_confirmation_sheet.dart';
import 'package:coach_studio/features/settings/presentation/widgets/settings_action_tile.dart';
import 'package:coach_studio/features/settings/presentation/widgets/settings_info_card.dart';
import 'package:coach_studio/features/settings/presentation/widgets/settings_info_row.dart';
import 'package:coach_studio/features/settings/presentation/widgets/settings_profile_card.dart';
import 'package:coach_studio/features/settings/presentation/widgets/settings_section_header.dart';
import 'package:coach_studio/features/settings/presentation/widgets/settings_version_footer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Account settings: identity card, read-only account info and the two
/// session actions (change password / sign out), each opening a bottom
/// sheet. Compositional only; the dot-grid canvas and the floating bottom
/// navigation come from the shell (`ScaffoldWithBottomNav`).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _confirmLogout(BuildContext context, AuthUser user) async {
    final cubit = context.read<AuthCubit>();
    final confirmed = await LogoutConfirmationSheet.show(
      context,
      userName: user.displayName,
    );
    if (confirmed) await cubit.logout();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          MaxWidthBox(
            maxWidth: AppContentWidth.form,
            child: AppHeader(
              title: 'تنظیمات',
              subTitle: 'مدیریت حساب و تنظیمات امنیتی',
              action: AppCircleIconButton(
                label: 'تغییر حالت نمایش',
                child: Icon(
                  Icons.dark_mode_outlined,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.horizontalPadding,
                AppSpacing.verticalPadding,
                AppSpacing.horizontalPadding,
                AppSpacing.bottomNavClearance,
              ),
              child: MaxWidthBox(
                maxWidth: AppContentWidth.form,
                child: BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    if (state is! AuthAuthenticated) return const SizedBox();
                    return _Content(
                      user: state.user,
                      onChangePassword: () => ChangePasswordSheet.show(context),
                      onLogout: () => _confirmLogout(context, state.user),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final AuthUser user;
  final VoidCallback onChangePassword;
  final VoidCallback onLogout;

  const _Content({
    required this.user,
    required this.onChangePassword,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsProfileCard(user: user),
        const SizedBox(height: AppSpacing.md + 4),
        const SettingsSectionHeader(
          title: 'اطلاعات حساب کاربری',
          tag: '',
          tagColor: AppColors.accentDark,
        ),
        const SizedBox(height: AppSpacing.sm),
        SettingsInfoCard(
          rows: [
            SettingsInfoRow(
              icon: _infoIcon(HugeIcons.strokeRoundedUserAccount),
              label: 'نام کاربری',
              value: user.username,
              ltr: true,
            ),
            SettingsInfoRow(
              icon: _infoIcon(HugeIcons.strokeRoundedSmartphone),
              label: 'شماره موبایل',
              value: user.phone.persianNumber,
              ltr: true,
              letterSpacing: 0.4,
            ),
            SettingsInfoRow(
              icon: _infoIcon(HugeIcons.strokeRoundedMail01),
              label: 'ایمیل',
              value: user.email,
              ltr: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md + 4),
        const SettingsSectionHeader(
          title: 'امنیت و نشست کاربری',
          tag: '',
          tagColor: AppColors.primary,
        ),
        const SizedBox(height: 10),
        SettingsActionTile(
          icon: const Icon(
            Icons.key_rounded,
            size: 22,
            color: AppColors.accentDark,
          ),
          title: 'تغییر رمز عبور',
          subtitle: 'به‌روزرسانی گذرواژه و امنیت حساب',
          onTap: onChangePassword,
        ),
        const SizedBox(height: 10),
        SettingsActionTile(
          tone: SettingsActionTone.danger,
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedLogout01,
            size: 22,
            color: AppColors.rose,
            strokeWidth: 2.2,
          ),
          title: 'خروج از حساب',
          subtitle: 'پایان نشست فعلی در این دستگاه',
          onTap: onLogout,
        ),
        const SizedBox(height: 14),
        const SettingsVersionFooter(),
      ],
    );
  }

  static Widget _infoIcon(List<List<dynamic>> icon) => HugeIcon(
    icon: icon,
    size: 20,
    color: AppColors.primary,
    strokeWidth: 2.1,
  );
}

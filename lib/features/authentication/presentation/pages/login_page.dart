import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/buttons/app_gradient_button.dart';
import 'package:coach_studio/core/widgets/display/app_dot_grid_background.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/inputs/app_text_field.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:coach_studio/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final outcome = await context.read<AuthCubit>().login(
        _identifierController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      switch (outcome) {
        case LoginOutcome.success:
          // The router's redirect reacts to AuthCubit's new state.
          break;
        case LoginOutcome.invalidCredentials:
          sl<AppNotification>().error(
            'نام کاربری/ایمیل یا رمز عبور اشتباه است.',
          );
        case LoginOutcome.network:
          sl<AppNotification>().error(
            'اتصال به سرور برقرار نشد. اینترنت خود را بررسی کنید.',
          );
        case LoginOutcome.tooManyAttempts:
          sl<AppNotification>().error(
            'تلاش‌های ناموفق زیاد بود. چند دقیقه بعد دوباره امتحان کنید.',
          );
        case LoginOutcome.serverError:
          sl<AppNotification>().error(
            'خطایی در سرور رخ داد. لطفاً بعداً دوباره تلاش کنید.',
          );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const SizedBox.expand(child: AppDotGridBackground()),
          SizedBox.expand(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primarySoft.withValues(alpha: 0.7),
                    AppColors.accentSoft.withValues(alpha: 0.5),
                  ],
                  stops: const [0.5, 1.5],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 52,
                ),
                child: MaxWidthBox(
                  maxWidth: AppContentWidth.form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 62,
                            height: 62,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: AppColors.accentGradient,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              boxShadow: AppShadows.accentGlow,
                            ),
                            child: HugeIcon(
                              icon: HugeIcons.strokeRoundedDumbbell01,
                              size: 32,
                              color: AppColors.onPrimary,
                              strokeWidth: 2,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text('ورود به حساب', style: AppTextStyles.display),
                          const SizedBox(height: 8),
                          Text(
                            'برای مدیریت برنامه‌های تمرینی وارد شوید',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.subtitle.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      _LoginFormCard(
                        formKey: _formKey,
                        identifierController: _identifierController,
                        passwordController: _passwordController,
                        isSubmitting: _isSubmitting,
                        onSubmit: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginFormCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController identifierController;
  final TextEditingController passwordController;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  const _LoginFormCard({
    required this.formKey,
    required this.identifierController,
    required this.passwordController,
    required this.isSubmitting,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: const EdgeInsets.all(22),
      radius: AppRadius.sheet,
      child: AutofillGroup(
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'نام کاربری',
                filled: true,
                controller: identifierController,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                hint: 'نام کاربری یا ایمیل',
                prefixIcn: HugeIcon(
                  icon: HugeIcons.strokeRoundedUserIdVerification,
                  color: AppColors.textSecondary,
                  size: 22,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'الزامی';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'رمز عبور',
                filled: true,
                controller: passwordController,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) {
                  if (!isSubmitting) onSubmit();
                },
                hint: 'رمز عبور',
                prefixIcn: HugeIcon(
                  icon: HugeIcons.strokeRoundedLockPassword,
                  color: AppColors.textSecondary,
                  size: 22,
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الزامی';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => context.pushNamed(AppRouteNames.forgotPassword),
                  child: Text(
                    'فراموشی رمز عبور؟',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.accentDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50),
              AppGradientButton(
                text: 'ورود به پنل مربی',
                isLoading: isSubmitting,
                onPressed: isSubmitting ? null : onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

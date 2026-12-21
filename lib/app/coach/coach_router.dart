import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/app/routing/app_routes.dart';
import 'package:coach_studio/app/routing/go_router_refresh_stream.dart';
import 'package:coach_studio/app/coach/coach_shell.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/feedback/app_error_state.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_detail_page.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_form_page.dart';
import 'package:coach_studio/features/athlete/presentation/pages/athlete_list_page.dart';
import 'package:coach_studio/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:coach_studio/features/authentication/presentation/cubit/auth_state.dart';
import 'package:coach_studio/features/authentication/presentation/pages/forgot_password_page.dart';
import 'package:coach_studio/features/authentication/presentation/pages/login_page.dart';
import 'package:coach_studio/features/authentication/presentation/pages/reset_password_page.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:coach_studio/features/exercises/presentation/pages/exercise_detail_page.dart';
import 'package:coach_studio/features/settings/presentation/pages/settings_page.dart';
import 'package:coach_studio/features/authentication/presentation/pages/splash_page.dart';
import 'package:coach_studio/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:coach_studio/features/exercises/presentation/pages/exercise_list_page.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/program_exercise_details.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/program_exercise_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/create_workout_program_page.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/exercise_configuration_page.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/program_exercise_wizard/program_exercise_wizard_page.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/workout_program_detail/workout_program_detail_page.dart';
import 'package:coach_studio/features/workout_programs/presentation/pages/workout_program_list_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');
  static final GlobalKey<NavigatorState> _dashboardBranchNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'dashboardBranch');
  static final GlobalKey<NavigatorState> _exerciseBranchNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'exerciseBranch');
  static final GlobalKey<NavigatorState> _programBranchNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'programBranch');
  static final GlobalKey<NavigatorState> _settingsBranchNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'settingsBranch');
  static final GlobalKey<NavigatorState> _athleteBranchNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'athletesBranch');

  /// Only same-app paths are accepted; auth/splash pages are never a target.
  static String? _safeFrom(String? from) {
    if (from == null || !from.startsWith('/') || from.startsWith('//')) {
      return null;
    }
    final path = Uri.tryParse(from)?.path;
    const blocked = {
      AppRoutes.splash,
      AppRoutes.login,
      AppRoutes.forgotPassword,
      AppRoutes.resetPassword,
    };
    if (path == null || blocked.contains(path)) return null;
    return from;
  }

  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: GoRouterRefreshStream(sl<AuthCubit>().stream),

    // Defense in depth ONLY (see RCA). Every route below is designed to
    // rebuild its required state from the URL + data layer alone, so
    // this should rarely fire — but if something we haven't anticipated
    // still slips through, this keeps it a recoverable screen instead
    // of an uncontrolled white screen.
    errorBuilder: (context, state) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: AppErrorState(
            title: 'مشکلی پیش آمد',
            message: 'این صفحه در دسترس نیست.',
            retryLabel: 'بازگشت به صفحه اصلی',
            onRetry: () => context.goNamed(AppRouteNames.workoutProgramsList),
          ),
        ),
      );
    },

    redirect: (context, state) {
      final authState = sl<AuthCubit>().state;
      final location = state.matchedLocation;

      final isSplash = location == AppRoutes.splash;
      final isResetRoute = location == AppRoutes.resetPassword;
      final isAuthRoute =
          location == AppRoutes.login ||
          location == AppRoutes.forgotPassword ||
          isResetRoute;

      // Session restoration in progress.
      if (authState is AuthInitial || authState is AuthLoading) {
        // The reset link must keep its ?email=&token= query.
        if (isSplash || isResetRoute) return null;
        // Remember the wanted location so a refresh / deep link survives the splash.
        return Uri(
          path: AppRoutes.splash,
          queryParameters: {'from': state.uri.toString()},
        ).toString();
      }

      if (authState is! AuthAuthenticated) {
        return isAuthRoute ? null : AppRoutes.login;
      }

      // Authenticated.
      if (isSplash) {
        return _safeFrom(state.uri.queryParameters['from']) ??
            AppRoutes.dashboard;
      }

      if (isResetRoute) return null;

      if (isAuthRoute) return AppRoutes.dashboard;
      return null;
    },

    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRouteNames.splash,
        parentNavigatorKey: navigatorKey,
        builder: (_, _) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRouteNames.login,
        parentNavigatorKey: navigatorKey,
        builder: (_, _) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: AppRouteNames.forgotPassword,
        parentNavigatorKey: navigatorKey,
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        name: AppRouteNames.resetPassword,
        parentNavigatorKey: navigatorKey,
        builder: (_, state) {
          final email = state.uri.queryParameters['email'];
          final token = state.uri.queryParameters['token'];
          return ResetPasswordPage(initialEmail: email, initialToken: token);
        },
      ),

      // Branch order MUST match the item order in GlassBottomNav:
      // Dashboard, Programs, Exercises, Settings.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ScaffoldWithBottomNav(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: _dashboardBranchNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRouteNames.dashboard,
                builder: (_, _) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _programBranchNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.workoutProgramsList,
                name: AppRouteNames.workoutProgramsList,
                builder: (_, _) => const WorkoutProgramListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _athleteBranchNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.athletes,
                name: AppRouteNames.athletes,
                builder: (_, _) => const AthleteListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _exerciseBranchNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.exercises,
                name: AppRouteNames.exercises,
                builder: (_, _) => const ExerciseListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _settingsBranchNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: AppRouteNames.settings,
                builder: (_, _) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: AppRoutes.exerciseDetail,
        name: AppRouteNames.exerciseDetail,
        parentNavigatorKey: navigatorKey,
        builder: (_, state) {
          final seed = state.extra;
          return ExerciseDetailPage(
            exerciseId: state.pathParameters['exerciseId']!,
            seedExercise: seed is Exercise ? seed : null,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.createWorkoutProgram,
        name: AppRouteNames.createWorkoutProgram,
        parentNavigatorKey: navigatorKey,
        builder: (_, state) {
          // Edit mode is signalled by ?programId=... (URL-derivable),
          // not by extra.
          final programId = state.uri.queryParameters['programId'];
          final seed = state.extra;
          return CreateWorkoutProgramPage(
            programId: programId,
            seedProgram: seed is WorkoutProgram ? seed : null,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.createAthlete,
        name: AppRouteNames.createAthlete,
        parentNavigatorKey: navigatorKey,
        builder: (_, _) => const AthleteFormPage(),
      ),
      GoRoute(
        path: AppRoutes.editAthlete,
        name: AppRouteNames.editAthlete,
        parentNavigatorKey: navigatorKey,
        builder: (_, state) {
          final seed = state.extra;
          return AthleteFormPage(
            athleteId: state.pathParameters['athleteId'],
            seedAthlete: seed is Athlete ? seed : null,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.athleteDetail,
        name: AppRouteNames.athleteDetail,
        parentNavigatorKey: navigatorKey,
        builder: (_, state) =>
            AthleteDetailPage(athleteId: state.pathParameters['athleteId']!),
      ),

      // Program Detail + its entire internal flow. ProgramExerciseCubit
      // is scoped to this ShellRoute subtree so the Detail page and the
      // wizard share it.
      ShellRoute(
        parentNavigatorKey: navigatorKey,
        builder: (context, state, child) {
          return BlocProvider(
            create: (_) => sl<ProgramExerciseCubit>(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: AppRoutes.workoutProgramDetail,
            name: AppRouteNames.workoutProgramDetail,
            builder: (_, state) {
              final programId = state.pathParameters['programId']!;
              final seed = state.extra;
              return WorkoutProgramDetailPage(
                programId: programId,
                seedProgram: seed is WorkoutProgram ? seed : null,
              );
            },
            routes: [
              // Editing an EXISTING program exercise — single step,
              // keyed entirely by programExerciseId.
              GoRoute(
                path: 'program-exercises/:programExerciseId/edit',
                name: AppRouteNames.editProgramExercise,
                builder: (_, state) {
                  final programExerciseId =
                      state.pathParameters['programExerciseId']!;
                  final seed = state.extra;
                  return ExerciseConfigurationPage(
                    programExerciseId: programExerciseId,
                    seedDetails: seed is ProgramExerciseDetails ? seed : null,
                  );
                },
              ),

              // The ENTIRE add-exercise wizard lives behind this ONE
              // route/ONE URL. There is deliberately no nested GoRoute
              // per step — see ProgramExerciseWizardCubit for step
              // transitions — so there's nothing left for browser/system
              // Back to desynchronize from.
              GoRoute(
                path: 'program-exercises/create',
                name: AppRouteNames.createProgramExercise,
                builder: (_, state) {
                  final programId = state.pathParameters['programId']!;
                  final day = int.tryParse(
                    state.uri.queryParameters['day'] ?? '',
                  );
                  final seed = state.extra;
                  return ProgramExerciseWizardPage(
                    programId: programId,
                    seedProgram: seed is WorkoutProgram ? seed : null,
                    day: day,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

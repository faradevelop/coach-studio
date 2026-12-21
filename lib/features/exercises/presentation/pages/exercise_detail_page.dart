import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/buttons/app_button.dart';
import 'package:coach_studio/core/widgets/display/app_surface.dart';
import 'package:coach_studio/core/widgets/navigation/custom_app_bar.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_cubit.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_state.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/exercise_info_section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Exercise detail. Registered in BOTH routers; the edit button is shown
/// only when [canManage] is true (admin).
class ExerciseDetailPage extends StatelessWidget {
  final String exerciseId;
  final Exercise? seedExercise;
  final bool canManage;

  const ExerciseDetailPage({
    super.key,
    required this.exerciseId,
    this.seedExercise,
    this.canManage = false,
  });

  Exercise? _resolve(ExerciseState state) {
    if (state is ExerciseLoaded) {
      for (final e in state.exercises) {
        if (e.id == exerciseId) return e;
      }
    }
    return seedExercise;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExerciseCubit, ExerciseState>(
      builder: (context, state) {
        final exercise = _resolve(state);
        if (exercise == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: LoadingAnimationWidget.hexagonDots(
                color: AppColors.primary,
                size: 40,
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                MaxWidthBox(
                  maxWidth: AppContentWidth.detail,
                  child: InnerPagesAppBar(
                    rightButton: null,
                    title: exercise.name,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                    child: MaxWidthBox(
                      maxWidth: AppContentWidth.detail,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppSurface(
                            padding: const EdgeInsets.all(20),
                            child: ExerciseInfoSection(exercise: exercise),
                          ),
                          if (canManage) ...[
                            const SizedBox(height: 20),
                            AppButton(
                              text: 'ویرایش',
                              onPressed: () => context.pushNamed(
                                AppRouteNames.editExercise,
                                pathParameters: {'exerciseId': exercise.id},
                                extra: exercise,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

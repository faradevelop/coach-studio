import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_cubit.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_state.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/exercise_form.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class EditExercisePage extends StatelessWidget {
  final String exerciseId;
  final Exercise? seedExercise;

  const EditExercisePage({
    super.key,
    required this.exerciseId,
    this.seedExercise,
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<ExerciseCubit, ExerciseState>(
        builder: (context, state) {
          final exercise = _resolve(state);
          if (exercise == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final isLoading = state is ExerciseLoaded && state.isSubmitting;
          return ExerciseForm(
            // New key per exercise: initial values are read once.
            key: ValueKey(exercise.id),
            exercise: exercise,
            isLoading: isLoading,
            onSubmit: (update) async {
              final success = await context
                  .read<ExerciseCubit>()
                  .updateExercise(exercise.id, update);
              if (!context.mounted) return;
              if (!success) {
                sl<AppNotification>().error('ویرایش تمرین ناموفق بود.');
                return;
              }
              sl<AppNotification>().success('تمرین با موفقیت ویرایش شد.');
              context.pop();
            },
          );
        },
      ),
    );
  }
}

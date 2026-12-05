import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_cubit.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_state.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/exercise_form.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/exercise_meta_gate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AddExercisePage extends StatelessWidget {
  const AddExercisePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ExerciseMetaGate(
        child: BlocBuilder<ExerciseCubit, ExerciseState>(
          builder: (context, state) {
            final isLoading = state is ExerciseLoaded && state.isSubmitting;
            return ExerciseForm(
              muscleGroups: context.read<ExerciseCubit>().muscleGroups,
              isLoading: isLoading,
              onSubmit: (exercise) async {
                final success = await context.read<ExerciseCubit>().addExercise(
                  exercise,
                );
                if (!context.mounted) return;

                if (!success) {
                  sl<AppNotification>().error('افزودن تمرین ناموفق بود.');
                  return;
                }

                sl<AppNotification>().success('تمرین با موفقیت اضافه شد.');
                context.pop();
              },
            );
          },
        ),
      ),
    );
  }
}

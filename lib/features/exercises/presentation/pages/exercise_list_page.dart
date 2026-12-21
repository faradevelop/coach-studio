import 'dart:async';

import 'package:coach_studio/app/routing/app_route_names.dart';
import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/widgets/display/app_header.dart';
import 'package:coach_studio/core/widgets/feedback/app_error_state.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:coach_studio/core/widgets/responsive/responsive_grid.dart';
import 'package:coach_studio/features/exercises/domain/entities/equipment.dart';
import 'package:coach_studio/features/exercises/domain/entities/exercise_filter.dart';
import 'package:coach_studio/features/exercises/domain/entities/muscle_group.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_cubit.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_filter_cubit.dart';
import 'package:coach_studio/features/exercises/presentation/cubit/exercise_state.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/empty_exercises.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/exercise_actions.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/exercise_card.dart';
import 'package:coach_studio/features/exercises/presentation/widgets/exercise_search_section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

class ExerciseListPage extends StatefulWidget {
  /// false = read-only Exercise Bank (Coach app); true = admin (menu + edit).
  final bool canManage;
  const ExerciseListPage({super.key, this.canManage = false});

  @override
  State<ExerciseListPage> createState() => _ExerciseListPageState();
}

class _ExerciseListPageState extends State<ExerciseListPage> {
  static const double _hPadding = 20;
  static const _searchDebounce = Duration(milliseconds: 400);

  final _searchController = TextEditingController();
  late final ExerciseFilterCubit _filterCubit;
  Timer? _debounce;
  late String _lastSearch;

  List<MuscleGroup> _muscleGroups = const [];
  List<Equipment> _equipment = const [];

  @override
  void initState() {
    super.initState();
    // The ExerciseCubit is app-wide: restore its applied filter.
    final applied = context.read<ExerciseCubit>().filter;
    _filterCubit = ExerciseFilterCubit(applied);
    _lastSearch = applied.search;
    _searchController.text = applied.search;
    _loadMeta();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _filterCubit.close();
    super.dispose();
  }

  Future<void> _loadMeta() async {
    final cubit = context.read<ExerciseCubit>();
    final ok = await cubit.ensureMetaLoaded();
    if (!mounted || !ok) return;
    setState(() {
      _muscleGroups = cubit.muscleGroups;
      _equipment = cubit.equipment;
    });
  }

  void _onFilterChanged(ExerciseFilter filter) {
    _debounce?.cancel();
    final cubit = context.read<ExerciseCubit>();
    if (filter.search != _lastSearch) {
      _lastSearch = filter.search;
      _debounce = Timer(_searchDebounce, () {
        if (mounted) cubit.applyFilter(filter);
      });
    } else {
      cubit.applyFilter(filter); // chip change: no debounce
    }
  }

  void _openDetail(BuildContext context, exercise) {
    context.pushNamed(
      AppRouteNames.exerciseDetail,
      pathParameters: {'exerciseId': exercise.id},
      extra: exercise,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ExerciseFilterCubit>.value(
      value: _filterCubit,
      child: BlocListener<ExerciseFilterCubit, ExerciseFilter>(
        listener: (_, f) => _onFilterChanged(f),
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<ExerciseCubit, ExerciseState>(
            builder: (context, state) {
              final cubit = context.read<ExerciseCubit>();
              final filter = cubit.filter;
              final total = cubit.totalExercises;
              final showTools =
                  state is ExerciseLoaded &&
                  (state.exercises.isNotEmpty || !filter.isEmpty);

              return Column(
                children: [
                  MaxWidthBox(
                    maxWidth: AppContentWidth.shell,
                    child: AppHeader(
                      title: 'حرکات',
                      subTitle: total == null
                          ? 'بانک حرکات استودیو'
                          : '${total.persianNumber} حرکت در استودیو',
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (showTools)
                    MaxWidthBox(
                      maxWidth: AppContentWidth.shell,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: _hPadding,
                        ),
                        child: ExerciseSearchSection(
                          controller: _searchController,
                          onSearchChanged: _filterCubit.applySearch,
                          availableGroups: _muscleGroups,
                          availableEquipment: _equipment,
                          resultCount: filter.isEmpty
                              ? null
                              : state.exercises.length,
                        ),
                      ),
                    ),
                  Expanded(child: _buildBody(context, state, filter)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ExerciseState state,
    ExerciseFilter filter,
  ) {
    return switch (state) {
      ExerciseInitial() => const SizedBox(),
      ExerciseLoading() => Center(
        child: LoadingAnimationWidget.hexagonDots(
          color: AppColors.primary,
          size: 40,
        ),
      ),
      ExerciseError() => AppErrorState(
        onRetry: () => context.read<ExerciseCubit>().loadExercises(),
      ),
      ExerciseLoaded(:final exercises) =>
        exercises.isEmpty
            ? (filter.isEmpty
                  ? const EmptyExercises(addMessage: false)
                  : const Center(
                      child: Text(
                        'تمرینی یافت نشد!',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                    ))
            : ResponsiveGrid(
                breakpoints: const [
                  ResponsiveGridBreakpoint(minWidth: 0, columns: 1),
                  ResponsiveGridBreakpoint(minWidth: 650, columns: 2),
                  ResponsiveGridBreakpoint(minWidth: 1000, columns: 3),
                ],
                itemExtent: ExerciseCard.extent,
                mainAxisSpacing: 4,
                crossAxisSpacing: 12,
                padding: const EdgeInsets.fromLTRB(
                  _hPadding,
                  12,
                  _hPadding,
                  112,
                ),
                itemCount: exercises.length,
                itemBuilder: (_, index) {
                  final exercise = exercises[index];
                  return ExerciseCard(
                    exercise: exercise,
                    onTap: () => _openDetail(context, exercise),
                    // Coaches get no menu at all.
                    onMenuTap: widget.canManage
                        ? () => ExerciseActions.showMenu(context, exercise)
                        : null,
                  );
                },
              ),
    };
  }
}

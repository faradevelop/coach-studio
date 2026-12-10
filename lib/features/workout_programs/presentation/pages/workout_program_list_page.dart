import 'dart:async';

import 'package:coach_studio/core/localization/extensions/number_extensions.dart';
import 'package:coach_studio/core/di/injection_container.dart';
import 'package:coach_studio/core/notifications/domain/app_notification.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_shadows.dart';
import 'package:coach_studio/core/theme/app_spacing.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:coach_studio/core/widgets/display/app_header.dart';
import 'package:coach_studio/core/widgets/display/pressable_scale.dart';
import 'package:coach_studio/core/widgets/feedback/app_error_state.dart';
import 'package:coach_studio/core/widgets/inputs/custom_search_bar.dart';
import 'package:coach_studio/core/widgets/responsive/responsive_grid.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program.dart';
import 'package:coach_studio/features/workout_programs/domain/entities/workout_program_filter.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_state.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/create_program_sheet.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_actions/workout_program_actions.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/program_status_tabs.dart';
import 'package:coach_studio/features/workout_programs/presentation/widgets/workout_program_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

class WorkoutProgramListPage extends StatelessWidget {
  const WorkoutProgramListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _WorkoutProgramListView();
  }
}

class _WorkoutProgramListView extends StatefulWidget {
  const _WorkoutProgramListView();

  @override
  State<_WorkoutProgramListView> createState() =>
      _WorkoutProgramListViewState();
}

class _WorkoutProgramListViewState extends State<_WorkoutProgramListView> {
  static const double _horizontalPadding = 20;

  late final TextEditingController _searchController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // The cubit is app-wide, so the applied filter outlives this page.
    _searchController = TextEditingController(
      text: context.read<WorkoutProgramCubit>().filter.search,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _apply(WorkoutProgramFilter filter) async {
    final ok = await context.read<WorkoutProgramCubit>().applyFilter(filter);
    if (!mounted || ok) return;
    sl<AppNotification>().error('جستجوی برنامه‌ها ناموفق بود.');
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final cubit = context.read<WorkoutProgramCubit>();
      final search = value.trim();
      if (search == cubit.filter.search) return;
      _apply(cubit.filter.copyWith(search: search));
    });
  }

  Future<void> _createProgram() async {
    final created = await CreateProgramSheet.show(context);
    if (created == null || !mounted) return;
    WorkoutProgramActions.openDetail(context, created);
  }

  /// Counters are computed from the FULL list, so they don't change while a
  /// server-side filter is applied.
  static Map<ProgramStatusFilter, int> _counts(List<WorkoutProgram> programs) {
    final drafts = programs.where((p) => p.isTemplate).length;
    return {
      ProgramStatusFilter.all: programs.length,
      ProgramStatusFilter.template: drafts,
      ProgramStatusFilter.assigned: programs.length - drafts,
    };
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<WorkoutProgramCubit, WorkoutProgramState>(
        builder: (context, state) {
          final filter = context.read<WorkoutProgramCubit>().filter;
          final programs = state is WorkoutProgramLoaded
              ? state.programs
              : const <WorkoutProgram>[];
          final showTools = programs.isNotEmpty;

          return Column(
            children: [
              AppHeader(
                title: 'برنامه‌های تمرینی',
                subTitle: state is WorkoutProgramLoaded
                    ? '${programs.length.persianNumber} برنامه در استودیو'
                    : 'مدیریت برنامه‌های استودیو',
                action: _CreateProgramButton(onTap: _createProgram),
              ),
              Expanded(
                child: NestedScrollView(
                  floatHeaderSlivers: false,
                  physics: const ClampingScrollPhysics(),
                  headerSliverBuilder: (context, innerBoxIsScrolled) => [
                    if (showTools) ...[
                      // Search bar: collapses and fades out on scroll.
                      SliverPersistentHeader(
                        delegate: _SearchBarDelegate(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                        ),
                      ),
                      // Status tabs: stay pinned at the top.
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _PinnedHeaderDelegate(
                          extent: 62,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: _horizontalPadding,
                              vertical: 6,
                            ),
                            child: ProgramStatusTabs(
                              selected: filter.status,
                              counts: _counts(programs),
                              onChanged: (status) =>
                                  _apply(filter.copyWith(status: status)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                  body: _buildBody(state),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(WorkoutProgramState state) {
    return switch (state) {
      WorkoutProgramInitial() => const SizedBox(),

      WorkoutProgramLoading() => Center(
        child: LoadingAnimationWidget.hexagonDots(
          color: AppColors.primary,
          size: 40,
        ),
      ),

      WorkoutProgramLoaded(:final programs, :final visiblePrograms) =>
        programs.isEmpty
            ? const _EmptyProgramsState()
            : visiblePrograms.isEmpty
            ? Center(
                child: Text(
                  'برنامه‌ای یافت نشد!',
                  style: AppTextStyles.subtitle.copyWith(fontSize: 15),
                ),
              )
            : _buildGrid(visiblePrograms),

      WorkoutProgramError() => AppErrorState(
        onRetry: () => context.read<WorkoutProgramCubit>().loadPrograms(),
      ),
    };
  }

  Widget _buildGrid(List<WorkoutProgram> programs) {
    return ResponsiveGrid(
      // A card needs ~300px: two columns only when the content is wide.
      breakpoints: const [
        ResponsiveGridBreakpoint(minWidth: 0, columns: 1),
        ResponsiveGridBreakpoint(minWidth: 720, columns: 2),
      ],
      itemExtent: WorkoutProgramCard.extent,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      padding: const EdgeInsets.fromLTRB(
        _horizontalPadding,
        12,
        _horizontalPadding,
        AppSpacing.bottomNavClearance,
      ),
      itemCount: programs.length,
      itemBuilder: (_, index) {
        final program = programs[index];
        // `context` is the page's (not the item's): it outlives the card.
        return WorkoutProgramCard(
          program: program,
          onMenuTap: () => WorkoutProgramActions.showMenu(context, program),
          onEditTap: () => WorkoutProgramActions.openDetail(context, program),
        );
      },
    );
  }
}

class _CreateProgramButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CreateProgramButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: 'ساخت برنامه تمرینی جدید',
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.ctaGradient,
          boxShadow: AppShadows.orangeAura,
        ),
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedAdd01,
          size: 24,
          color: AppColors.onPrimary,
          strokeWidth: 2.6,
        ),
      ),
    );
  }
}

class _EmptyProgramsState extends StatelessWidget {
  const _EmptyProgramsState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedClipboard,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('برنامه‌ای وجود ندارد!', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'با کلیک روی  +  اولین برنامه را ایجاد کنید',
              style: AppTextStyles.subtitle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBarDelegate({required this.controller, required this.onChanged});

  @override
  double get minExtent => 0;

  @override
  double get maxExtent => 72;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final progress = (shrinkOffset / maxExtent).clamp(0.0, 1.0);

    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1.0 - progress,
        child: Opacity(
          opacity: 1.0 - progress,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: CustomSearchBar(
              hint: 'جستجوی برنامه یا ورزشکار...',
              controller: controller,
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SearchBarDelegate oldDelegate) {
    return oldDelegate.controller != controller ||
        oldDelegate.onChanged != onChanged;
  }
}

/// Fixed-height pinned header (the tabs change with the filter/counts, so it
/// always rebuilds).
class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double extent;
  final Widget child;

  const _PinnedHeaderDelegate({required this.extent, required this.child});

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(height: extent, child: child);
  }

  @override
  bool shouldRebuild(covariant _PinnedHeaderDelegate oldDelegate) => true;
}

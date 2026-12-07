import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/features/athlete/domain/entities/athlete_summary.dart';
import 'package:coach_studio/features/athlete/presentation/cubit/athlete_cubit.dart';
import 'package:coach_studio/features/athlete/presentation/cubit/athlete_state.dart';
import 'package:coach_studio/features/dashboard/domain/entities/programs_summary.dart';
import 'package:coach_studio/features/dashboard/presentation/widgets/dashboard_stat_card.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_cubit.dart';
import 'package:coach_studio/features/workout_programs/presentation/cubit/workout_program_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Three equal, report-only stat cards (all programs / drafts / athletes).
class DashboardStatsSection extends StatelessWidget {
  const DashboardStatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    // IntrinsicHeight: the draft label wraps to two lines, and all three
    // cards must stay the same height.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _ProgramsStatCard(
              label: 'همه برنامه‌ها',
              icon: HugeIcons.strokeRoundedLayers01,
              color: AppColors.primary,
              background: AppColors.primarySoft,
              select: (summary) => summary.total,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ProgramsStatCard(
              label: 'برنامه‌های پیش‌نویس',
              icon: HugeIcons.strokeRoundedFileEdit,
              color: AppColors.secondary,
              background: AppColors.surfaceVariant,
              select: (summary) => summary.templates,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _AthleteStatCard(
              label: 'ورزشکارها',
              icon: HugeIcons.strokeRoundedActivity01,
              color: AppColors.accentDark,
              background: AppColors.accentSoft,
              select: (summary) => summary.total,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _statIcon(List<List<dynamic>> icon, Color color) =>
    HugeIcon(icon: icon, size: 16, color: color, strokeWidth: 2.3);

class _ProgramsStatCard extends StatelessWidget {
  final String label;
  final List<List<dynamic>> icon;
  final Color color;
  final Color background;
  final int Function(ProgramsSummary summary) select;

  const _ProgramsStatCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
    required this.select,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkoutProgramCubit, WorkoutProgramState>(
      builder: (context, state) {
        return switch (state) {
          WorkoutProgramLoaded(:final programs) => DashboardStatCard(
            icon: _statIcon(icon, color),
            iconBackground: background,
            accentColor: color,
            label: label,
            value: select(ProgramsSummary.fromPrograms(programs)),
          ),
          WorkoutProgramError() => DashboardStatCard(
            icon: _statIcon(icon, color),
            iconBackground: background,
            accentColor: color,
            label: label,
            hasError: true,
          ),
          WorkoutProgramInitial() || WorkoutProgramLoading() =>
            DashboardStatCard(
              icon: _statIcon(icon, color),
              iconBackground: background,
              accentColor: color,
              label: label,
              isLoading: true,
            ),
        };
      },
    );
  }
}

class _AthleteStatCard extends StatelessWidget {
  final String label;
  final List<List<dynamic>> icon;
  final Color color;
  final Color background;
  final int Function(AthleteSummary summary) select;

  const _AthleteStatCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
    required this.select,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AthleteCubit, AthleteState>(
      builder: (context, state) {
        return switch (state) {
          AthleteLoaded(:final summary, :final athletes) => DashboardStatCard(
            icon: _statIcon(icon, color),
            iconBackground: background,
            accentColor: color,
            label: label,
            value: select(summary ?? AthleteSummary.fromAthletes(athletes)),
          ),
          AthleteError() => DashboardStatCard(
            icon: _statIcon(icon, color),
            iconBackground: background,
            accentColor: color,
            label: label,
            hasError: true,
          ),
          AthleteInitial() || AthleteLoading() => DashboardStatCard(
            icon: _statIcon(icon, color),
            iconBackground: background,
            accentColor: color,
            label: label,
            isLoading: true,
          ),
        };
      },
    );
  }
}

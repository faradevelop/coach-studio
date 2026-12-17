import 'package:coach_studio/core/theme/app_breakpoints.dart';
import 'package:coach_studio/core/widgets/display/app_dot_grid_background.dart';
import 'package:coach_studio/core/widgets/responsive/max_width_box.dart';
import 'package:coach_studio/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:coach_studio/features/dashboard/presentation/widgets/dashboard_hero_card.dart';
import 'package:coach_studio/features/dashboard/presentation/widgets/dashboard_programs_overview.dart';
import 'package:coach_studio/features/dashboard/presentation/widgets/dashboard_quick_actions.dart';
import 'package:coach_studio/features/dashboard/presentation/widgets/dashboard_stats_section.dart';
import 'package:material_ui/material_ui.dart';

/// Top-level destination. Purely compositional: every section reads the
/// app-wide Cubits itself, so only the section whose state changed rebuilds.
///
/// Layout: a fixed top bar, then a scrolling body. The body's bottom padding
/// leaves room for the floating bottom navigation.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const double _horizontalPadding = 20;
  static const double _sectionGap = 14;
  static const double _bottomNavClearance = 112;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: AppDotGridBackground()),
        SafeArea(
          bottom: false,
          child: Column(
            children: [
              const MaxWidthBox(
                maxWidth: AppContentWidth.shell,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    _horizontalPadding,
                    14,
                    _horizontalPadding,
                    8,
                  ),
                  child: DashboardHeader(),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    _horizontalPadding,
                    6,
                    _horizontalPadding,
                    _bottomNavClearance,
                  ),
                  child: const MaxWidthBox(
                    maxWidth: AppContentWidth.shell,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DashboardHeroCard(),
                        SizedBox(height: _sectionGap),
                        DashboardQuickActions(),
                        SizedBox(height: _sectionGap),
                        DashboardStatsSection(),
                        SizedBox(height: _sectionGap),
                        DashboardProgramsOverview(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

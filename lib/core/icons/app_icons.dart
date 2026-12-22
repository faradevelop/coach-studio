import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart' show Icons;

/// Semantic icon catalog of the app. The ONLY file (besides `app_icon.dart`)
/// that knows which package each glyph comes from.
///
/// Names describe the concept, not the glyph. Left/right names are physical
/// (the app is RTL).
abstract final class AppIcons {
  AppIcons._();

  // ── App sections ────────────────────────────────────────
  static const AppIconData dashboard = AppIconData.huge(
    HugeIcons.strokeRoundedHome04,
  );
  static const AppIconData programs = AppIconData.huge(
    HugeIcons.strokeRoundedTask01,
  );
  static const AppIconData athletes = AppIconData.huge(
    HugeIcons.strokeRoundedUserMultiple02,
  );
  static const AppIconData dumbbell = AppIconData.huge(
    HugeIcons.strokeRoundedDumbbell01,
  );
  static const AppIconData settings = AppIconData.huge(
    HugeIcons.strokeRoundedSettings01,
  );
  static const AppIconData account = AppIconData.huge(
    HugeIcons.strokeRoundedUserAccount,
  );
  static const AppIconData notifications = AppIconData.huge(
    HugeIcons.strokeRoundedNotification01,
  );
  static const AppIconData logout = AppIconData.huge(
    HugeIcons.strokeRoundedLogout01,
  );

  // ── Actions ─────────────────────────────────────────────
  static const AppIconData add = AppIconData.huge(HugeIcons.strokeRoundedAdd01);
  static const AppIconData addRounded = AppIconData.material(Icons.add_rounded);
  static const AppIconData addCircle = AppIconData.material(
    Icons.add_circle_outline,
  );
  static const AppIconData increase = AppIconData.huge(
    HugeIcons.strokeRoundedPlusSign,
  );
  static const AppIconData decrease = AppIconData.huge(
    HugeIcons.strokeRoundedMinusSign,
  );
  static const AppIconData edit = AppIconData.huge(
    HugeIcons.strokeRoundedEdit02,
  );
  static const AppIconData delete = AppIconData.huge(
    HugeIcons.strokeRoundedDelete02,
  );
  static const AppIconData deleteAlternate = AppIconData.huge(
    HugeIcons.strokeRoundedDelete03,
  );
  static const AppIconData copy = AppIconData.huge(
    HugeIcons.strokeRoundedCopy01,
  );
  static const AppIconData close = AppIconData.material(Icons.close_rounded);
  static const AppIconData check = AppIconData.material(Icons.check_rounded);
  static const AppIconData checkCircle = AppIconData.material(
    Icons.check_circle_rounded,
  );
  static const AppIconData checkCircleOutline = AppIconData.material(
    Icons.check_circle_outline_rounded,
  );
  static const AppIconData tick = AppIconData.huge(
    HugeIcons.strokeRoundedTick02,
  );
  static const AppIconData search = AppIconData.material(Icons.search_rounded);
  static const AppIconData moreHorizontal = AppIconData.huge(
    HugeIcons.strokeRoundedMoreHorizontal,
  );
  static const AppIconData moreVertical = AppIconData.material(
    Icons.more_vert_rounded,
  );
  static const AppIconData visibility = AppIconData.huge(
    HugeIcons.strokeRoundedView,
  );
  static const AppIconData visibilityOff = AppIconData.huge(
    HugeIcons.strokeRoundedViewOffSlash,
  );
  static const AppIconData pdf = AppIconData.huge(HugeIcons.strokeRoundedPdf02);
  static const AppIconData archive = AppIconData.huge(
    HugeIcons.strokeRoundedArchiveArrowDown,
  );
  static const AppIconData unarchive = AppIconData.huge(
    HugeIcons.strokeRoundedArchiveArrowUp,
  );
  static const AppIconData archiveOutlined = AppIconData.material(
    Icons.archive_outlined,
  );
  static const AppIconData unarchiveOutlined = AppIconData.material(
    Icons.unarchive_outlined,
  );
  static const AppIconData repeat = AppIconData.material(Icons.repeat_rounded);
  static const AppIconData transfer = AppIconData.huge(
    HugeIcons.strokeRoundedArrowDataTransferHorizontal,
  );
  static const AppIconData swapVertical = AppIconData.material(
    Icons.swap_vert_rounded,
  );
  static const AppIconData sort = AppIconData.huge(
    HugeIcons.strokeRoundedArrowUpDown,
  );
  static const AppIconData tune = AppIconData.huge(
    HugeIcons.strokeRoundedSlidersHorizontal,
  );
  static const AppIconData filter = AppIconData.huge(
    HugeIcons.strokeRoundedFilterMailSquare,
  );

  // ── Arrows / chevrons (physical directions) ─────────────
  static const AppIconData chevronRight = AppIconData.material(
    Icons.chevron_right_rounded,
  );
  static const AppIconData chevronLeft = AppIconData.material(
    Icons.chevron_left_rounded,
  );
  static const AppIconData chevronDown = AppIconData.material(
    Icons.keyboard_arrow_down_rounded,
  );
  static const AppIconData arrowLeft = AppIconData.huge(
    HugeIcons.strokeRoundedArrowLeft01,
  );
  static const AppIconData arrowBackIos = AppIconData.material(
    Icons.arrow_back_ios_new_rounded,
  );
  static const AppIconData arrowForwardIos = AppIconData.material(
    Icons.arrow_forward_ios_rounded,
  );

  // ── Status / feedback ───────────────────────────────────
  static const AppIconData alert = AppIconData.huge(
    HugeIcons.strokeRoundedAlert02,
  );
  static const AppIconData info = AppIconData.material(
    Icons.info_outline_rounded,
  );
  static const AppIconData verifiedUser = AppIconData.material(
    Icons.verified_user_outlined,
  );
  static const AppIconData premium = AppIconData.material(
    Icons.workspace_premium_rounded,
  );
  static const AppIconData darkMode = AppIconData.material(
    Icons.dark_mode_outlined,
  );

  // ── People / contact / security ─────────────────────────
  static const AppIconData person = AppIconData.material(Icons.person_rounded);
  static const AppIconData personOutline = AppIconData.material(
    Icons.person_outline_rounded,
  );
  static const AppIconData personOff = AppIconData.material(
    Icons.person_off_rounded,
  );
  static const AppIconData personAdd = AppIconData.huge(
    HugeIcons.strokeRoundedUserAdd02,
  );
  static const AppIconData userId = AppIconData.huge(
    HugeIcons.strokeRoundedUserIdVerification,
  );
  static const AppIconData userWarning = AppIconData.huge(
    HugeIcons.strokeRoundedUserWarning02,
  );
  static const AppIconData lockPassword = AppIconData.huge(
    HugeIcons.strokeRoundedLockPassword,
  );
  static const AppIconData key = AppIconData.material(Icons.key_rounded);
  static const AppIconData phone = AppIconData.huge(
    HugeIcons.strokeRoundedSmartphone,
  );
  static const AppIconData call = AppIconData.huge(
    HugeIcons.strokeRoundedCall02,
  );
  static const AppIconData mail = AppIconData.huge(
    HugeIcons.strokeRoundedMail01,
  );

  // ── Calendar / time ─────────────────────────────────────
  static const AppIconData calendar = AppIconData.huge(
    HugeIcons.strokeRoundedCalendar03,
  );
  static const AppIconData calendarAdd = AppIconData.huge(
    HugeIcons.strokeRoundedCalendarAdd01,
  );
  static const AppIconData calendarDays = AppIconData.huge(
    HugeIcons.strokeRoundedCalendarDays,
  );
  static const AppIconData calendarDay = AppIconData.huge(
    HugeIcons.strokeRoundedCalendar05,
  );
  static const AppIconData dateRange = AppIconData.material(
    Icons.date_range_rounded,
  );
  static const AppIconData timer = AppIconData.huge(
    HugeIcons.strokeRoundedStopWatch,
  );
  static const AppIconData tempo = AppIconData.huge(
    HugeIcons.strokeRoundedPendulum,
  );
  static const AppIconData history = AppIconData.huge(
    HugeIcons.strokeRounded24HoursClock,
  );

  // ── Training domain ─────────────────────────────────────
  static const AppIconData target = AppIconData.huge(
    HugeIcons.strokeRoundedTarget02,
  );
  static const AppIconData level = AppIconData.huge(
    HugeIcons.strokeRoundedLowSignal,
  );
  static const AppIconData fire = AppIconData.huge(
    HugeIcons.strokeRoundedFire02,
  );
  static const AppIconData layers = AppIconData.huge(
    HugeIcons.strokeRoundedLayers01,
  );
  static const AppIconData flash = AppIconData.huge(
    HugeIcons.strokeRoundedFlash,
  );
  static const AppIconData bolt = AppIconData.material(Icons.bolt_rounded);
  static const AppIconData stretching = AppIconData.huge(
    HugeIcons.strokeRoundedWorkoutStretching,
  );
  static const AppIconData workoutRun = AppIconData.huge(
    HugeIcons.strokeRoundedWorkoutRun,
  );
  static const AppIconData gymnastic = AppIconData.huge(
    HugeIcons.strokeRoundedGymnastic,
  );
  static const AppIconData fitnessCenter = AppIconData.material(
    Icons.fitness_center_rounded,
  );
  static const AppIconData circle = AppIconData.material(Icons.circle);
  static const AppIconData magicWand = AppIconData.huge(
    HugeIcons.strokeRoundedMagicWand01,
  );
  static const AppIconData configure = AppIconData.huge(
    HugeIcons.strokeRoundedSettings05,
  );
  static const AppIconData height = AppIconData.material(
    Icons.straighten_rounded,
  );
  static const AppIconData weight = AppIconData.material(
    Icons.monitor_weight_outlined,
  );
  static const AppIconData heartMonitor = AppIconData.material(
    Icons.monitor_heart_outlined,
  );

  // ── Notes / documents ───────────────────────────────────
  static const AppIconData draft = AppIconData.huge(
    HugeIcons.strokeRoundedFileEdit,
  );
  static const AppIconData note = AppIconData.huge(HugeIcons.strokeRoundedNote);
  static const AppIconData noteDone = AppIconData.huge(
    HugeIcons.strokeRoundedNoteDone,
  );
  static const AppIconData noteRemove = AppIconData.huge(
    HugeIcons.strokeRoundedNoteRemove,
  );
  static const AppIconData notes = AppIconData.material(Icons.notes_rounded);
  static const AppIconData stickyNote = AppIconData.huge(
    HugeIcons.strokeRoundedStickyNote01,
  );
  static const AppIconData clipboard = AppIconData.huge(
    HugeIcons.strokeRoundedClipboard,
  );
  static const AppIconData taskAdd = AppIconData.huge(
    HugeIcons.strokeRoundedTaskAdd01,
  );
}

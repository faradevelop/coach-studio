import 'package:coach_studio/core/widgets/sheets/single_select_bottom_sheet.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// What the user can pick from the header menu.
enum AthleteDetailAction {
  editPersonal,
  editPhysical,
  archive,
  restore;

  String get label => switch (this) {
    AthleteDetailAction.editPersonal => 'ویرایش اطلاعات فردی',
    AthleteDetailAction.editPhysical => 'ویرایش وضعیت جسمانی',
    AthleteDetailAction.archive => 'بایگانی کردن ورزشکار',
    AthleteDetailAction.restore => 'بازگردانی ورزشکار',
  };

  List<List<dynamic>> get icon => switch (this) {
    AthleteDetailAction.editPersonal => HugeIcons.strokeRoundedEdit02,
    AthleteDetailAction.editPhysical => HugeIcons.strokeRoundedEdit02,
    AthleteDetailAction.archive => HugeIcons.strokeRoundedArchiveArrowDown,
    AthleteDetailAction.restore => HugeIcons.strokeRoundedArchiveArrowUp,
  };
}

/// Header menu as the app's single-select bottom sheet. Resolves to the
/// chosen [AthleteDetailAction], or `null` when dismissed.
///
/// Archived athletes can't be edited, so they only get "restore".
abstract final class AthleteDetailMenuSheet {
  AthleteDetailMenuSheet._();

  static Future<AthleteDetailAction?> show(
    BuildContext context, {
    required bool isArchived,
  }) {
    return SingleSelectBottomSheet.show<AthleteDetailAction>(
      context: context,
      title: 'گزینه‌های ورزشکار',
      options: isArchived
          ? const [AthleteDetailAction.restore]
          : const [
              AthleteDetailAction.editPersonal,
              AthleteDetailAction.editPhysical,
              AthleteDetailAction.archive,
            ],
      labelBuilder: (a) => a.label,
      iconBuilder: (a) => a.icon,
    );
  }
}

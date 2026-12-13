import 'package:coach_studio/core/widgets/sheets/single_select_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// What the user can pick from the header menu.
enum AthleteDetailAction {
  edit,
  archive,
  restore;

  String get label => switch (this) {
    AthleteDetailAction.edit => 'ویرایش اطلاعات',
    AthleteDetailAction.archive => 'بایگانی کردن ورزشکار',
    AthleteDetailAction.restore => 'بازگردانی ورزشکار',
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
          : const [AthleteDetailAction.edit, AthleteDetailAction.archive],
      labelBuilder: (a) => a.label,
    );
  }
}

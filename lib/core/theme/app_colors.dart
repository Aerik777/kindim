import 'package:material_ui/material_ui.dart';

class AppColors {
  // Brand palette
  static const primary = Color(0xFF083335); // app bar, buttons, headings
  static const secondary = Color(
    0xFFF49C0E,
  ); // highlights, icons, notifications
  static const background = Color(0xFFFFFCF6); // screen background
  static const surface = Color(0xFFFFFFFF); // cards, input fields
  static const lightTeal = Color(0xFFE8F0EF); // secondary backgrounds
  static const text = Color(0xFF263536); // body text

  // Status colours for expiry and limits (plans.md §8.3, §8.6). Not part of the brand palette.
  static const safe = Color(0xFF2E7D32);
  static const warning = secondary;
  static const danger = Color(0xFFC62828);
  static const soon = Color(0xFFF9A825); // "expiring soon" yellow
  static const unknown = Color(0xFF78909C);
}

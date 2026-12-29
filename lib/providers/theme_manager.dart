import 'package:flutter/material.dart';

/// Poori app ka light / dark mode yahan se control hota hai.
/// MaterialApp (main.dart) is ko sunta hai, Settings ka switch isay badalta hai.
class ThemeManager {
  static final ValueNotifier<ThemeMode> themeMode =
  ValueNotifier<ThemeMode>(ThemeMode.light);

  static bool get isDark => themeMode.value == ThemeMode.dark;

  static void setDark(bool value) {
    themeMode.value = value ? ThemeMode.dark : ThemeMode.light;
  }
}
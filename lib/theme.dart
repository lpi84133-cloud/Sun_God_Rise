import 'package:flutter/material.dart';

/// Warm desert / gold palette that matches the Egyptian art style.
class AppColors {
  AppColors._();

  static const Color gold = Color(0xFFF4C430);
  static const Color deepGold = Color(0xFFC9971B);
  static const Color sand = Color(0xFFE8C286);
  static const Color darkSand = Color(0xFF8A5A22);
  static const Color turquoise = Color(0xFF17B7B0);
  static const Color night = Color(0xFF2A1B0A);
  static const Color panel = Color(0xCC241605);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.night,
    fontFamily: 'Roboto',
    colorScheme: const ColorScheme.dark(
      primary: AppColors.gold,
      secondary: AppColors.turquoise,
      surface: AppColors.night,
    ),
    useMaterial3: true,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
  );
}

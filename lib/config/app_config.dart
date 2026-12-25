import 'package:flutter/material.dart';

/// Single configuration file for Hoppel Hill brand identity, colors, and gameplay constants.
class AppConfig {
  AppConfig._();

  // Game Name (single source of truth in Dart config)
  static const String appName = 'Hoppel Hill';

  // Taglines
  static const String taglineDe = 'Dein kleines Haustier-Abenteuer!';
  static const String taglineEn = 'Your Little Pet Adventure!';

  // Brand Palette
  static const Color skyBlue = Color(0xFF56C1F0);
  static const Color sunnyYellow = Color(0xFFFFD43B);
  static const Color meadowGreen = Color(0xFF5CC85C);
  static const Color carrotOrange = Color(0xFFFF922B);

  // Supporting UI Colors (soft, child-friendly contrast)
  static const Color creamWhite = Color(0xFFFFFCF2);
  static const Color softSky = Color(0xFFD8F3FF);
  static const Color nightSky = Color(0xFF1F345C);
  static const Color deepMeadow = Color(0xFF3E9C43);
  static const Color warmBrown = Color(0xFF5A3E2B);
  static const Color softPink = Color(0xFFFF8FAB);

  // Gameplay Constants (gentle, stress-free)
  static const int maxPetStat = 5;
  static const int carrotRoundGoal = 10;
  static const int dailyTaskCount = 3;
}

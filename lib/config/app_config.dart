import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Single configuration file for Hoppel Hill brand identity, colors, and monetization/compliance settings.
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

  // Privacy Policy URL (opened behind parental gate; offline summary also included in-app)
  static const String privacyPolicyUrl =
      'https://haristahirbhatti.github.io/hoppel_hill/privacy';

  // One-time non-consumable purchase ID ("Remove Ads + extra rooms" on Android / "Extra Rooms" on iOS)
  static const String unlockBundleProductId = 'hoppel_hill_unlock_all';

  // Android-only Google Play Families Ad Configuration (iOS has zero third-party ads)
  static const bool useTestAds = kDebugMode;
  static const String androidTestInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';
  // TODO: Replace with your live Google Play Families AdMob Interstitial unit ID before Play Store release.
  static const String androidProdInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  static String get activeAndroidInterstitialAdUnitId => useTestAds
      ? androidTestInterstitialAdUnitId
      : androidProdInterstitialAdUnitId;

  // Strict ad frequency caps (shown only after a finished activity)
  static const int minActivitiesBetweenAds = 2;
  static const Duration adCooldown = Duration(minutes: 3);
  static const int maxAdsPerSession = 3;
}

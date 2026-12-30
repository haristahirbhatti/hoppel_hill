# Hoppel Hill

**Hoppel Hill** is a gentle, offline-first mobile pet care game for children aged 3–7 built with Flutter (Android & iOS).

- **German tagline:** Dein kleines Haustier-Abenteuer!
- **English tagline:** Your Little Pet Adventure!
- **Single app config:** `lib/config/app_config.dart`

## Features (Version 1)
1. **Home Screen:** Hoppel's Hill with animated Bello (puppy), Hoppel (bunny), and Luna (kitten), plus a Parental-Gated Privacy Policy button and Parent Settings button.
2. **Pet Care:** Feed, bathe, and tuck each pet into bed with gentle animations, sound effects, and German/English voice instructions.
3. **Mini-Game:** Catch falling carrots with Hoppel (stress-free, no game-over timer).
4. **Room Decoration:** Drag-and-drop cozy room decorator with persistent local layout (plus 2 extra rooms unlocked via the one-time purchase).
5. **Daily Challenges & Sticker Book:** 3 gentle daily tasks that reward collectible stickers, resetting on a new day with zero penalty if a day is missed.
6. **15-Day Hill Festival Leaderboard & Animal Unlocking:** Offline, Play Families–safe 15-day leaderboard where catching carrots, caring for pets, and completing daily tasks earn points; finishing in the Top 3 after 15 days unlocks new careable animals (**Fipsi** the Fox, **Pippa** the Duckling, **Milo** the Bear Cub).

## Privacy & Store Release Checklist (Play Store / App Store)

- **Offline & No Data Collection:** Progress is saved locally via `shared_preferences`. No accounts, chat, analytics, location, camera, or microphone permissions are used.
- **Android Ads (Google Play Families):**
  - Implemented via the Android-only local plugin `packages/hoppel_android_ads` using `play-services-ads` with `TAG_FOR_CHILD_DIRECTED_TREATMENT_TRUE`, `TAG_FOR_UNDER_AGE_OF_CONSENT_TRUE`, `MAX_AD_CONTENT_RATING_G`, and non-personalized requests (`npa=1`).
  - `com.google.android.gms.permission.AD_ID` is explicitly removed in `android/app/src/main/AndroidManifest.xml`.
  - Test ad IDs are used automatically in debug builds (`kDebugMode`). Before releasing on Google Play:
    1. Replace `ca-app-pub-3940256099942544~3347511713` in `android/app/src/main/AndroidManifest.xml` with your production AdMob App ID.
    2. Replace `androidProdInterstitialAdUnitId` in `lib/config/app_config.dart` with your production AdMob Interstitial Ad Unit ID.
    3. Configure your release keystore/signing in `android/app/build.gradle.kts` (`signingConfigs.release`).
    4. Host your live privacy policy page and update `AppConfig.privacyPolicyUrl` in `lib/config/app_config.dart`.
- **iOS (Kids Category Ready):** `packages/hoppel_android_ads` registers only the `android` platform, so **no third-party ad SDK** is compiled into the iOS binary.
- **One-Time Purchase:** Configure the non-consumable product ID `hoppel_hill_unlock_all` (`AppConfig.unlockBundleProductId`) in Google Play Console ("Remove Ads + Extra Rooms") and App Store Connect ("Extra Rooms").

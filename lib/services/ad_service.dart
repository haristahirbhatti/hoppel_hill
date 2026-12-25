import 'package:flutter/foundation.dart';
import 'package:hoppel_android_ads/hoppel_android_ads.dart';

import '../config/app_config.dart';

/// Platform-compliant ad controller:
/// - iOS: strictly zero third-party ads (never loads or shows anything).
/// - Android: Google Play Families child-directed, non-personalized, no AD_ID,
///   test ads in debug mode, only after a finished activity, frequency-capped.
class AdService {
  final bool enableNativeBridge;
  final DateTime Function() _clock;

  int _activitiesSinceLastAd = 0;
  int _adsShownThisSession = 0;
  DateTime? _lastAdShownAt;
  bool _initialized = false;

  AdService({
    this.enableNativeBridge = true,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  bool get isAndroidAdPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  int get adsShownThisSession => _adsShownThisSession;
  int get activitiesSinceLastAd => _activitiesSinceLastAd;

  Future<void> initialize({required bool adsRemoved}) async {
    if (adsRemoved || !isAndroidAdPlatform || !enableNativeBridge || _initialized) {
      return;
    }
    _initialized = true;
    await HoppelAndroidAds.initialize();
    await HoppelAndroidAds.preloadInterstitial(
      AppConfig.activeAndroidInterstitialAdUnitId,
    );
  }

  bool canShowAdNow({required bool adsRemoved}) {
    if (adsRemoved || !isAndroidAdPlatform) return false;
    if (_adsShownThisSession >= AppConfig.maxAdsPerSession) return false;
    if (_activitiesSinceLastAd < AppConfig.minActivitiesBetweenAds) {
      return false;
    }
    final last = _lastAdShownAt;
    if (last != null && _clock().difference(last) < AppConfig.adCooldown) {
      return false;
    }
    return true;
  }

  /// Call only after the child finishes an activity (never mid-activity).
  Future<bool> recordFinishedActivityAndMaybeShowAd({
    required bool adsRemoved,
  }) async {
    if (adsRemoved || !isAndroidAdPlatform) return false;
    _activitiesSinceLastAd++;

    if (!canShowAdNow(adsRemoved: adsRemoved)) {
      return false;
    }

    var shown = false;
    if (enableNativeBridge) {
      shown = await HoppelAndroidAds.showInterstitial(
        AppConfig.activeAndroidInterstitialAdUnitId,
      );
    } else {
      shown = true;
    }

    if (shown) {
      _activitiesSinceLastAd = 0;
      _adsShownThisSession++;
      _lastAdShownAt = _clock();
    }
    return shown;
  }
}

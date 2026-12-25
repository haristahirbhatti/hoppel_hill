import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Android-only Google Play Families ad bridge.
/// Returns no-ops on iOS and all non-Android platforms so iOS includes no ad SDKs.
class HoppelAndroidAds {
  static const MethodChannel _channel =
      MethodChannel('com.hoppelhill/android_ads');

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> initialize() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('initialize');
    } catch (_) {}
  }

  static Future<void> preloadInterstitial(String adUnitId) async {
    if (!isSupported || adUnitId.isEmpty) return;
    try {
      await _channel.invokeMethod<void>(
        'preloadInterstitial',
        {'adUnitId': adUnitId},
      );
    } catch (_) {}
  }

  static Future<bool> showInterstitial(String adUnitId) async {
    if (!isSupported || adUnitId.isEmpty) return false;
    try {
      final shown = await _channel.invokeMethod<bool>(
        'showInterstitial',
        {'adUnitId': adUnitId},
      );
      return shown ?? false;
    } catch (_) {
      return false;
    }
  }
}

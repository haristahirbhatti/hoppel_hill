import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../l10n/app_strings.dart';

enum SoundEffect { tap, eat, splash, lullaby, carrot, sticker }

class AudioVoiceService {
  final AudioPlayer _player = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  final bool enablePlugins;
  bool _ttsConfigured = false;

  AudioVoiceService({this.enablePlugins = true});

  Future<void> playSfx(SoundEffect effect, {required bool enabled}) async {
    if (!enabled || !enablePlugins) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('audio/${effect.name}.wav'));
    } catch (_) {
      // Gracefully ignore audio errors on headless/test devices.
    }
  }

  Future<void> speak(
    String text, {
    required AppLanguage language,
    required bool enabled,
  }) async {
    if (!enabled || !enablePlugins || text.trim().isEmpty) return;
    try {
      if (!_ttsConfigured) {
        await _tts.setSpeechRate(0.45);
        await _tts.setPitch(1.08);
        await _tts.setVolume(0.95);
        _ttsConfigured = true;
      }
      await _tts.setLanguage(language == AppLanguage.de ? 'de-DE' : 'en-US');
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // Gracefully ignore TTS errors when engine is unavailable.
    }
  }

  Future<void> stopVoice() async {
    if (!enablePlugins) return;
    try {
      await _tts.stop();
    } catch (_) {}
  }

  void dispose() {
    if (!enablePlugins) return;
    try {
      _player.dispose();
      _tts.stop();
    } catch (_) {}
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n/app_strings.dart';
import '../models/daily_challenge.dart';
import '../models/game_state.dart';
import '../models/pet.dart';
import '../models/room_item.dart';
import '../services/audio_voice_service.dart';
import '../services/storage_service.dart';

class GameController extends ChangeNotifier {
  final StorageService _storage;
  final AudioVoiceService _audio;

  GameState _state;
  bool _loaded = false;
  StickerType? _lastUnlockedSticker;

  GameController({
    StorageService? storage,
    AudioVoiceService? audio,
    GameState? initialState,
  })  : _storage = storage ?? StorageService(),
        _audio = audio ?? AudioVoiceService(),
        _state = initialState ??
            GameState.initial(
              todayKey: (storage ?? StorageService()).todayKey(),
            );

  GameState get state => _state;
  bool get isLoaded => _loaded;
  AppStrings get strings => AppStrings(_state.language);
  StickerType? get lastUnlockedSticker => _lastUnlockedSticker;

  void clearLastUnlockedSticker() {
    if (_lastUnlockedSticker != null) {
      _lastUnlockedSticker = null;
      notifyListeners();
    }
  }

  Future<void> load({AppLanguage defaultLanguage = AppLanguage.en}) async {
    _state = await _storage.loadState(defaultLanguage: defaultLanguage);
    _loaded = true;
    notifyListeners();
  }

  /// Refreshes the 3 daily tasks automatically if a new calendar day started.
  Future<void> refreshDailyTasksIfNewDay([DateTime? now]) async {
    final today = _storage.todayKey(now);
    if (_state.lastChallengeDate == today) return;
    _state = _state.copyWith(
      lastChallengeDate: today,
      dailyTasks: GameState.defaultDailyTasksForDate(today),
    );
    notifyListeners();
    await _storage.saveState(_state);
  }

  PetState pet(PetType type) => _state.pets[type] ?? PetState(type: type);

  Future<void> setLanguage(AppLanguage language) async {
    if (_state.language == language) return;
    _state = _state.copyWith(language: language);
    notifyListeners();
    await _storage.saveState(_state);
    unawaited(_audio.playSfx(SoundEffect.tap, enabled: _state.soundEnabled));
  }

  Future<void> toggleLanguage() async {
    final next =
        _state.language == AppLanguage.en ? AppLanguage.de : AppLanguage.en;
    await setLanguage(next);
  }

  Future<void> toggleSound() async {
    _state = _state.copyWith(soundEnabled: !_state.soundEnabled);
    notifyListeners();
    await _storage.saveState(_state);
    if (_state.soundEnabled) {
      unawaited(_audio.playSfx(SoundEffect.tap, enabled: true));
    }
  }

  Future<void> toggleVoice() async {
    final next = !_state.voiceEnabled;
    _state = _state.copyWith(voiceEnabled: next);
    notifyListeners();
    await _storage.saveState(_state);
    if (!next) {
      unawaited(_audio.stopVoice());
    }
  }

  void speakPrompt(String text) {
    unawaited(
      _audio.speak(
        text,
        language: _state.language,
        enabled: _state.voiceEnabled,
      ),
    );
  }

  void playTap() {
    unawaited(_audio.playSfx(SoundEffect.tap, enabled: _state.soundEnabled));
  }

  Future<void> feedPet(PetType type) async {
    final current = pet(type);
    final updatedPet = current.copyWith(
      hunger: current.hunger + 1,
      isSleeping: false,
    );
    final pets = Map<PetType, PetState>.from(_state.pets)
      ..[type] = updatedPet;
    _state = _state.copyWith(pets: pets);
    _advanceDailyTask(DailyTaskKind.feedAnyPet, 1);
    notifyListeners();
    await _storage.saveState(_state);

    unawaited(_audio.playSfx(SoundEffect.eat, enabled: _state.soundEnabled));
    speakPrompt(strings.feedVoice(type));
  }

  Future<void> bathePet(PetType type) async {
    final current = pet(type);
    final updatedPet = current.copyWith(
      clean: current.clean + 1,
      isSleeping: false,
    );
    final pets = Map<PetType, PetState>.from(_state.pets)
      ..[type] = updatedPet;
    _state = _state.copyWith(pets: pets);
    _advanceDailyTask(DailyTaskKind.batheAnyPet, 1);
    notifyListeners();
    await _storage.saveState(_state);

    unawaited(_audio.playSfx(SoundEffect.splash, enabled: _state.soundEnabled));
    speakPrompt(strings.batheVoice(type));
  }

  Future<void> toggleSleepPet(PetType type) async {
    final current = pet(type);
    final goingToSleep = !current.isSleeping;
    final updatedPet = current.copyWith(
      isSleeping: goingToSleep,
      rest: goingToSleep ? current.rest + 1 : current.rest,
    );
    final pets = Map<PetType, PetState>.from(_state.pets)
      ..[type] = updatedPet;
    _state = _state.copyWith(pets: pets);
    if (goingToSleep) {
      _advanceDailyTask(DailyTaskKind.sleepAnyPet, 1);
    }
    notifyListeners();
    await _storage.saveState(_state);

    if (goingToSleep) {
      unawaited(
        _audio.playSfx(SoundEffect.lullaby, enabled: _state.soundEnabled),
      );
      speakPrompt(strings.sleepVoice(type));
    } else {
      unawaited(_audio.playSfx(SoundEffect.tap, enabled: _state.soundEnabled));
      speakPrompt(strings.wakeVoice(type));
    }
  }

  Future<void> recordCarrotsCaught(int count) async {
    if (count <= 0) return;
    _state = _state.copyWith(
      totalCarrotsCaught: _state.totalCarrotsCaught + count,
    );
    _advanceDailyTask(DailyTaskKind.catchCarrots, count);
    notifyListeners();
    await _storage.saveState(_state);
  }

  void playCarrotSound() {
    unawaited(_audio.playSfx(SoundEffect.carrot, enabled: _state.soundEnabled));
  }

  Future<void> addRoomItem(
    RoomItemType type, {
    double x = 0.5,
    double y = 0.65,
  }) async {
    final newItem = PlacedRoomItem(
      id: '${type.name}_${DateTime.now().microsecondsSinceEpoch}',
      type: type,
      x: x,
      y: y,
    );
    final updated = List<PlacedRoomItem>.from(_state.roomItems)..add(newItem);
    _state = _state.copyWith(roomItems: updated);
    _advanceDailyTask(DailyTaskKind.decorateRoom, 1);
    notifyListeners();
    await _storage.saveState(_state);
    unawaited(_audio.playSfx(SoundEffect.tap, enabled: _state.soundEnabled));
  }

  Future<void> moveRoomItem(String id, double x, double y) async {
    final updated = _state.roomItems
        .map((item) => item.id == id ? item.copyWith(x: x, y: y) : item)
        .toList();
    _state = _state.copyWith(roomItems: updated);
    _advanceDailyTask(DailyTaskKind.decorateRoom, 1);
    notifyListeners();
    await _storage.saveState(_state);
  }

  Future<void> removeRoomItem(String id) async {
    final updated = _state.roomItems.where((item) => item.id != id).toList();
    _state = _state.copyWith(roomItems: updated);
    notifyListeners();
    await _storage.saveState(_state);
    unawaited(_audio.playSfx(SoundEffect.tap, enabled: _state.soundEnabled));
  }

  Future<void> clearRoom() async {
    _state = _state.copyWith(roomItems: const []);
    notifyListeners();
    await _storage.saveState(_state);
    unawaited(_audio.playSfx(SoundEffect.tap, enabled: _state.soundEnabled));
  }

  void _advanceDailyTask(DailyTaskKind kind, int amount) {
    var earnedSticker = false;
    StickerType? newlyEarned;
    final updatedStickers = Map<StickerType, int>.from(_state.stickerCounts);

    final updatedTasks = _state.dailyTasks.map((task) {
      if (task.kind != kind || task.claimed) return task;
      final nextProgress = (task.progress + amount).clamp(0, task.target);
      final completedNow = nextProgress >= task.target;
      if (completedNow) {
        earnedSticker = true;
        newlyEarned = task.reward;
        updatedStickers[task.reward] =
            (updatedStickers[task.reward] ?? 0) + 1;
      }
      return task.copyWith(
        progress: nextProgress,
        claimed: completedNow,
      );
    }).toList();

    _state = _state.copyWith(
      dailyTasks: updatedTasks,
      stickerCounts: updatedStickers,
    );

    if (earnedSticker) {
      _lastUnlockedSticker = newlyEarned;
      unawaited(
        _audio.playSfx(SoundEffect.sticker, enabled: _state.soundEnabled),
      );
    }
  }

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }
}

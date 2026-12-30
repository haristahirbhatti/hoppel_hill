import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n/app_strings.dart';
import '../models/daily_challenge.dart';
import '../models/game_state.dart';
import '../models/leaderboard.dart';
import '../models/pet.dart';
import '../models/room_item.dart';
import '../services/ad_service.dart';
import '../services/audio_voice_service.dart';
import '../services/purchase_service.dart';
import '../services/storage_service.dart';

class GameController extends ChangeNotifier {
  final StorageService _storage;
  final AudioVoiceService _audio;
  final AdService _ads;
  late final PurchaseService _purchases;

  GameState _state;
  bool _loaded = false;
  StickerType? _lastUnlockedSticker;

  GameController({
    StorageService? storage,
    AudioVoiceService? audio,
    AdService? ads,
    PurchaseService? purchases,
    GameState? initialState,
  })  : _storage = storage ?? StorageService(),
        _audio = audio ?? AudioVoiceService(),
        _ads = ads ?? AdService(),
        _state = initialState ??
            GameState.initial(
              todayKey: (storage ?? StorageService()).todayKey(),
            ) {
    _purchases = purchases ??
        PurchaseService(
          onUnlocked: () {
            unawaited(grantUnlockAll());
          },
        );
  }

  GameState get state => _state;
  bool get isLoaded => _loaded;
  AppStrings get strings => AppStrings(_state.language);
  StickerType? get lastUnlockedSticker => _lastUnlockedSticker;
  AdService get adService => _ads;
  PurchaseService get purchaseService => _purchases;

  bool isRoomUnlocked(RoomTheme theme) =>
      theme == RoomTheme.cozyBedroom || _state.hasUnlockedAll;

  List<PetType> get unlockedPets => _state.unlockedPets;

  bool isPetUnlocked(PetType type) => _state.unlockedPets.contains(type);

  PetType? get nextUnlockablePet {
    for (final pet in PetTypeInfo.unlockablePets) {
      if (!_state.unlockedPets.contains(pet)) return pet;
    }
    return null;
  }

  int festivalDay([DateTime? now]) =>
      _state.season.currentDay(now ?? DateTime.now());

  bool isFestivalComplete([DateTime? now]) =>
      _state.season.isFinished(now ?? DateTime.now());

  List<LeaderboardEntry> leaderboardEntries([DateTime? now]) =>
      _state.season.buildStandings(now ?? DateTime.now());

  int playerRank([DateTime? now]) {
    final list = leaderboardEntries(now);
    final idx = list.indexWhere((e) => e.isPlayer);
    return idx == -1 ? list.length : idx + 1;
  }

  List<PlacedRoomItem> get activeRoomItems => _state.roomItems
      .where((item) => item.room == _state.activeRoom)
      .toList();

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
    unawaited(_ads.initialize(adsRemoved: _state.hasUnlockedAll));
    unawaited(_purchases.initialize());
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

  Future<void> grantUnlockAll() async {
    if (_state.hasUnlockedAll) return;
    _state = _state.copyWith(hasUnlockedAll: true);
    notifyListeners();
    await _storage.saveState(_state);
    unawaited(_audio.playSfx(SoundEffect.sticker, enabled: _state.soundEnabled));
  }

  Future<void> setDebugUnlockAll(bool unlocked) async {
    _state = _state.copyWith(
      hasUnlockedAll: unlocked,
      activeRoom: !unlocked ? RoomTheme.cozyBedroom : _state.activeRoom,
    );
    notifyListeners();
    await _storage.saveState(_state);
  }

  Future<void> selectRoom(RoomTheme theme) async {
    if (!isRoomUnlocked(theme)) return;
    if (_state.activeRoom == theme) return;
    _state = _state.copyWith(activeRoom: theme);
    notifyListeners();
    await _storage.saveState(_state);
    playTap();
  }

  /// Called only when a child completes an activity (e.g. mini-game round or pet care exit).
  Future<bool> onActivityFinished() async {
    return _ads.recordFinishedActivityAndMaybeShowAd(
      adsRemoved: _state.hasUnlockedAll,
    );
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
    _addFestivalPoints(5);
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
    _addFestivalPoints(5);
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
      _addFestivalPoints(5);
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
    _addFestivalPoints(count * 3);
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
      room: _state.activeRoom,
      type: type,
      x: x,
      y: y,
    );
    final updated = List<PlacedRoomItem>.from(_state.roomItems)..add(newItem);
    _state = _state.copyWith(roomItems: updated);
    _addFestivalPoints(5);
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
    final updated = _state.roomItems
        .where((item) => item.room != _state.activeRoom)
        .toList();
    _state = _state.copyWith(roomItems: updated);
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
      _addFestivalPoints(25);
      unawaited(
        _audio.playSfx(SoundEffect.sticker, enabled: _state.soundEnabled),
      );
    }
  }

  void _addFestivalPoints(int points) {
    if (points <= 0) return;
    _state = _state.copyWith(
      season: _state.season.copyWith(
        playerScore: _state.season.playerScore + points,
      ),
    );
  }

  /// Finishes the 15-day festival: Top 3 unlocks the next new animal, then starts the next 15-day cycle.
  Future<PetType?> claimSeasonRewardAndStartNext([DateTime? now]) async {
    final clockNow = now ?? DateTime.now();
    if (!isFestivalComplete(clockNow)) return null;

    final rank = playerRank(clockNow);
    PetType? newlyUnlocked;
    var updatedUnlocked = List<PetType>.from(_state.unlockedPets);

    if (rank <= 3) {
      final candidate = nextUnlockablePet;
      if (candidate != null) {
        newlyUnlocked = candidate;
        updatedUnlocked.add(candidate);
      }
    }

    final nextSeason = FestivalSeasonState(
      seasonNumber: _state.season.seasonNumber + 1,
      startDate: _storage.todayKey(clockNow),
      playerScore: 0,
      lastRewardedPet: newlyUnlocked,
    );

    _state = _state.copyWith(
      unlockedPets: updatedUnlocked,
      season: nextSeason,
    );
    notifyListeners();
    await _storage.saveState(_state);

    if (newlyUnlocked != null) {
      unawaited(
        _audio.playSfx(SoundEffect.sticker, enabled: _state.soundEnabled),
      );
      speakPrompt(strings.seasonDoneTop3Body(strings.petName(newlyUnlocked)));
    }
    return newlyUnlocked;
  }

  /// Debug helper so developers/testers can verify the Day 15 Top-3 unlock immediately.
  Future<void> debugTrigger15DayTop3([DateTime? now]) async {
    final clockNow = now ?? DateTime.now();
    final fifteenDaysAgo = clockNow.subtract(
      const Duration(days: FestivalSeasonState.durationDays),
    );
    final entries = _state.season
        .copyWith(startDate: _storage.todayKey(fifteenDaysAgo))
        .buildStandings(clockNow);
    final top3Threshold = entries.length >= 3 ? entries[2].score : 100;
    final neededScore = _state.season.playerScore >= top3Threshold
        ? _state.season.playerScore
        : top3Threshold + 10;

    _state = _state.copyWith(
      season: _state.season.copyWith(
        startDate: _storage.todayKey(fifteenDaysAgo),
        playerScore: neededScore,
      ),
    );
    notifyListeners();
    await _storage.saveState(_state);
  }

  @override
  void dispose() {
    _audio.dispose();
    _purchases.dispose();
    super.dispose();
  }
}

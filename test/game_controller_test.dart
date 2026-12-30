import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppel_hill/config/app_config.dart';
import 'package:hoppel_hill/l10n/app_strings.dart';
import 'package:hoppel_hill/models/daily_challenge.dart';
import 'package:hoppel_hill/models/game_state.dart';
import 'package:hoppel_hill/models/pet.dart';
import 'package:hoppel_hill/models/room_item.dart';
import 'package:hoppel_hill/services/ad_service.dart';
import 'package:hoppel_hill/services/audio_voice_service.dart';
import 'package:hoppel_hill/services/purchase_service.dart';
import 'package:hoppel_hill/services/storage_service.dart';
import 'package:hoppel_hill/state/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('GameController feeds, bathes, and sleeps pets and persists offline',
      () async {
    final storage = StorageService();
    final controller = GameController(
      storage: storage,
      audio: AudioVoiceService(enablePlugins: false),
    );
    await controller.load();

    final initialHunger = controller.pet(PetType.bello).hunger;
    await controller.feedPet(PetType.bello);
    expect(
      controller.pet(PetType.bello).hunger,
      (initialHunger + 1).clamp(0, AppConfig.maxPetStat),
    );

    final initialClean = controller.pet(PetType.luna).clean;
    await controller.bathePet(PetType.luna);
    expect(
      controller.pet(PetType.luna).clean,
      (initialClean + 1).clamp(0, AppConfig.maxPetStat),
    );

    expect(controller.pet(PetType.hoppel).isSleeping, isFalse);
    await controller.toggleSleepPet(PetType.hoppel);
    expect(controller.pet(PetType.hoppel).isSleeping, isTrue);

    // Reload from fresh controller to verify offline persistence
    final reloaded = GameController(
      storage: storage,
      audio: AudioVoiceService(enablePlugins: false),
    );
    await reloaded.load();
    expect(reloaded.pet(PetType.hoppel).isSleeping, isTrue);
    expect(
      reloaded.pet(PetType.bello).hunger,
      controller.pet(PetType.bello).hunger,
    );
  });

  test('Room items can be added, moved, and cleared', () async {
    final controller = GameController(
      audio: AudioVoiceService(enablePlugins: false),
    );
    await controller.load();

    final startCount = controller.state.roomItems.length;
    await controller.addRoomItem(RoomItemType.lamp, x: 0.3, y: 0.4);
    expect(controller.state.roomItems.length, startCount + 1);

    final added = controller.state.roomItems.last;
    await controller.moveRoomItem(added.id, 0.75, 0.80);
    final moved =
        controller.state.roomItems.firstWhere((e) => e.id == added.id);
    expect(moved.x, closeTo(0.75, 0.001));
    expect(moved.y, closeTo(0.80, 0.001));

    await controller.clearRoom();
    expect(controller.state.roomItems, isEmpty);
  });

  test('Daily tasks reward stickers and new day resets gently without penalty',
      () async {
    final storage = StorageService();
    final day1State = GameState.initial(todayKey: '2026-12-25').copyWith(
      dailyTasks: const [
        DailyTask(
          kind: DailyTaskKind.feedAnyPet,
          target: 1,
          reward: StickerType.goldenBone,
        ),
        DailyTask(
          kind: DailyTaskKind.catchCarrots,
          target: 5,
          reward: StickerType.happyCarrot,
        ),
        DailyTask(
          kind: DailyTaskKind.decorateRoom,
          target: 1,
          reward: StickerType.sunnyFlower,
        ),
      ],
    );
    await storage.saveState(day1State);

    final controller = GameController(
      storage: storage,
      audio: AudioVoiceService(enablePlugins: false),
      initialState: day1State,
    );

    await controller.feedPet(PetType.bello);
    expect(controller.state.stickerCounts[StickerType.goldenBone], 1);

    await controller.recordCarrotsCaught(5);
    expect(controller.state.stickerCounts[StickerType.happyCarrot], 1);

    // Simulating loading days later (e.g., missed days): stickers stay intact!
    final laterState = await storage.loadState(now: DateTime(2026, 12, 30));
    expect(laterState.stickerCounts[StickerType.goldenBone], 1);
    expect(laterState.stickerCounts[StickerType.happyCarrot], 1);
    expect(laterState.dailyTasks.length, 3);
    expect(laterState.dailyTasks.every((t) => !t.claimed), isTrue);

    // Refreshing while app stays open on a new day also keeps stickers and rotates tasks
    await controller.refreshDailyTasksIfNewDay(DateTime(2026, 12, 26));
    expect(controller.state.stickerCounts[StickerType.goldenBone], 1);
    expect(controller.state.dailyTasks.every((t) => !t.claimed), isTrue);
    expect(controller.state.lastChallengeDate, '2026-12-26');
  });

  test('AppStrings switches cleanly between English and German', () {
    const en = AppStrings(AppLanguage.en);
    const de = AppStrings(AppLanguage.de);

    expect(en.appName, AppConfig.appName);
    expect(en.tagline, 'Your Little Pet Adventure!');
    expect(de.tagline, 'Dein kleines Haustier-Abenteuer!');
  });

  test('AdService only shows on Android after activity cap and respects cooldown/removal',
      () async {
    var now = DateTime(2026, 12, 25, 12, 0);
    final ads = AdService(enableNativeBridge: false, clock: () => now);

    // iOS: never shows ads
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(ads.isAndroidAdPlatform, isFalse);
    expect(
      await ads.recordFinishedActivityAndMaybeShowAd(adsRemoved: false),
      isFalse,
    );

    // Android: requires minActivitiesBetweenAds (2), respects cooldown (3 min)
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(ads.isAndroidAdPlatform, isTrue);
    expect(
      await ads.recordFinishedActivityAndMaybeShowAd(adsRemoved: false),
      isFalse,
    );
    expect(
      await ads.recordFinishedActivityAndMaybeShowAd(adsRemoved: false),
      isTrue,
    );
    expect(ads.adsShownThisSession, 1);

    // Cooldown blocks immediate next ad even after 2 more activities
    await ads.recordFinishedActivityAndMaybeShowAd(adsRemoved: false);
    expect(
      await ads.recordFinishedActivityAndMaybeShowAd(adsRemoved: false),
      isFalse,
    );

    // Advance clock past cooldown -> allowed
    now = now.add(const Duration(minutes: 4));
    expect(
      await ads.recordFinishedActivityAndMaybeShowAd(adsRemoved: false),
      isTrue,
    );

    // Once adsRemoved is true, no ads ever show
    now = now.add(const Duration(minutes: 10));
    await ads.recordFinishedActivityAndMaybeShowAd(adsRemoved: true);
    expect(ads.adsShownThisSession, 2);

    debugDefaultTargetPlatformOverride = null;
  });

  test('One-time unlock unlocks extra rooms with independent item lists',
      () async {
    final controller = GameController(
      audio: AudioVoiceService(enablePlugins: false),
      ads: AdService(enableNativeBridge: false),
      purchases: PurchaseService(enableStorePlugin: false, onUnlocked: () {}),
    );
    await controller.load();

    expect(controller.isRoomUnlocked(RoomTheme.cozyBedroom), isTrue);
    expect(controller.isRoomUnlocked(RoomTheme.gardenPlayroom), isFalse);

    await controller.selectRoom(RoomTheme.gardenPlayroom);
    expect(controller.state.activeRoom, RoomTheme.cozyBedroom);

    await controller.grantUnlockAll();
    expect(controller.isRoomUnlocked(RoomTheme.gardenPlayroom), isTrue);

    await controller.selectRoom(RoomTheme.gardenPlayroom);
    expect(controller.state.activeRoom, RoomTheme.gardenPlayroom);
    await controller.addRoomItem(RoomItemType.plant);
    expect(controller.activeRoomItems.length, 1);

    await controller.selectRoom(RoomTheme.cozyBedroom);
    expect(controller.activeRoomItems.length, 2);
  });

  test('15-day leaderboard unlocks a new animal for Top 3 and persists offline',
      () async {
    final storage = StorageService();
    final controller = GameController(
      storage: storage,
      audio: AudioVoiceService(enablePlugins: false),
      ads: AdService(enableNativeBridge: false),
      purchases: PurchaseService(enableStorePlugin: false, onUnlocked: () {}),
    );
    await controller.load();

    expect(controller.unlockedPets, [
      PetType.bello,
      PetType.luna,
      PetType.hoppel,
    ]);
    expect(controller.isPetUnlocked(PetType.fipsi), isFalse);

    // Trigger Day 15 with Top 3 score
    await controller.debugTrigger15DayTop3();
    expect(controller.isFestivalComplete(), isTrue);
    expect(controller.playerRank(), lessThanOrEqualTo(3));

    final unlockedPet = await controller.claimSeasonRewardAndStartNext();
    expect(unlockedPet, PetType.fipsi);
    expect(controller.isPetUnlocked(PetType.fipsi), isTrue);
    expect(controller.state.season.seasonNumber, 2);
    expect(controller.state.season.playerScore, 0);

    // Verify persistence across reload
    final reloaded = GameController(
      storage: storage,
      audio: AudioVoiceService(enablePlugins: false),
      ads: AdService(enableNativeBridge: false),
      purchases: PurchaseService(enableStorePlugin: false, onUnlocked: () {}),
    );
    await reloaded.load();
    expect(reloaded.isPetUnlocked(PetType.fipsi), isTrue);
  });
}

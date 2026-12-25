import 'package:flutter_test/flutter_test.dart';
import 'package:hoppel_hill/config/app_config.dart';
import 'package:hoppel_hill/l10n/app_strings.dart';
import 'package:hoppel_hill/models/daily_challenge.dart';
import 'package:hoppel_hill/models/game_state.dart';
import 'package:hoppel_hill/models/pet.dart';
import 'package:hoppel_hill/models/room_item.dart';
import 'package:hoppel_hill/services/audio_voice_service.dart';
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
}
